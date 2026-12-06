extends Node3D
## The first fight. Builds the room and characters from the fight's content
## file, measures real time and passes it to the rules, and turns the player's
## clicks and keys into orders. All the rules live in rules/.

const PARTY_COLOURS: Dictionary[String, Color] = {
	"necromancer": Color(0.55, 0.25, 0.75),
	"thrall": Color(0.2, 0.5, 0.45),
	"apostate": Color(0.7, 0.75, 0.85),
}
const ENEMY_COLOUR: Color = Color(0.7, 0.2, 0.18)
## How close, in screen pixels beyond a character's outline, a click still picks them.
const CLICK_SLACK_PIXELS: float = 6.0
## How long an attack beam stays on screen, in seconds of real time.
const BEAM_SECONDS: float = 0.12
## The keys that pick the selected character's basic attack: 1 and 2.
const ATTACK_ACTIONS: Array[StringName] = [&"attack_1", &"attack_2"]

@onready var _camera: IsoCamera = $Camera
@onready var _clock_label: Label = $Hud/ClockLabel
@onready var _pause_label: Label = $Hud/PauseLabel
@onready var _attack_label: Label = $Hud/AttackLabel

var _battle: Battle
## The playthrough's seed, which decides everyone's height. 0 picks a new one
## each time the game opens, until saved games exist. Tests set it so they get
## the same heights every run.
var playthrough_seed: int = 0
var _views: Array[CharacterView] = []
var _selected_id: String = ""
var _unspent_seconds: float = 0.0
## The latest attack tick already drawn for each combatant, by id.
var _seen_attack_ticks: Dictionary[String, int] = {}
## A red ring under whoever the selected character is attacking.
var _target_ring: MeshInstance3D = MeshInstance3D.new()


func _ready() -> void:
	var setup: BattleSetup = BattleSetup.parse(ContentFiles.load_json(ContentFiles.FIRST_FIGHT))
	if not setup.is_valid():
		push_error("The first fight's layout has problems: %s" % "; ".join(setup.errors))
		return
	var sizes: BodySizes = BodySizes.parse(ContentFiles.load_json(ContentFiles.BODY_SIZES))
	if playthrough_seed == 0:
		playthrough_seed = randi_range(1, 2147483647)
	_battle = Battle.start(setup, sizes, playthrough_seed)
	if _battle == null:
		return
	# The fight opens paused, so the player can look around and give orders first.
	_battle.set_paused(true)
	_camera.pan_limit = maxf(setup.room_width, setup.room_depth) / 2.0
	var room := RoomView.new()
	room.name = "Room"
	add_child(room)
	room.build(setup)
	for member: Combatant in _battle.combatants():
		var view := CharacterView.new()
		add_child(view)
		var colour: Color = PARTY_COLOURS.get(member.id, ENEMY_COLOUR) \
			if member.team == Combatant.Team.PARTY else ENEMY_COLOUR
		view.setup(member, colour)
		view.sync(member)
		_views.append(view)
		_seen_attack_ticks[member.id] = member.last_attack_tick
	_target_ring.mesh = CharacterView._flat_ring(BattleSetup.BODY_RADIUS + 0.1,
		BattleSetup.BODY_RADIUS + 0.25, Color(0.95, 0.2, 0.15))
	_target_ring.visible = false
	add_child(_target_ring)
	_select(_first_party_member())


func _process(delta: float) -> void:
	if _battle == null:
		return
	if not _battle.is_paused():
		_unspent_seconds += delta
		var ticks: int = floori(_unspent_seconds / TurnClock.SECONDS_PER_TICK)
		if ticks > 0:
			_unspent_seconds -= ticks * TurnClock.SECONDS_PER_TICK
			for view: CharacterView in _views:
				view.begin_step(_battle.combatant(view.combatant_id))
			_battle.advance(ticks)
	# Draw everyone part-way into the latest step, so movement glides instead of
	# jumping. The drawing trails the rules by less than one step.
	var step_progress: float = _unspent_seconds / TurnClock.SECONDS_PER_TICK
	for view: CharacterView in _views:
		view.sync(_battle.combatant(view.combatant_id), step_progress)
	_hide_unseen_enemies()
	_draw_new_attacks()
	var selected: Combatant = _battle.combatant(_selected_id)
	if selected != null and not selected.is_alive():
		_select(_first_party_member())
	_show_selected_target()
	_show_attack_choice()
	var clock: TurnClock = _battle.clock
	_clock_label.text = "Turn %d   (%.1f seconds)" % [clock.completed_turns() + 1, clock.elapsed_seconds()]
	_pause_label.visible = _battle.is_paused()


func _unhandled_input(event: InputEvent) -> void:
	if _battle == null:
		return
	if event.is_action_pressed("pause_toggle"):
		# Leftover time is kept, so the drawing holds still instead of twitching.
		_battle.set_paused(not _battle.is_paused())
		get_viewport().set_input_as_handled()
		return
	for number: int in range(ATTACK_ACTIONS.size()):
		if event.is_action_pressed(ATTACK_ACTIONS[number]):
			if not _selected_id.is_empty():
				_battle.choose_attack(_selected_id, number)
			get_viewport().set_input_as_handled()
			return
	var click := event as InputEventMouseButton
	if click == null or not click.pressed:
		return
	if click.button_index == MOUSE_BUTTON_LEFT:
		# A click that hits no party member keeps the current selection.
		var clicked: String = _character_under(click.position, Combatant.Team.PARTY)
		if not clicked.is_empty():
			_select(clicked)
		get_viewport().set_input_as_handled()
	elif click.button_index == MOUSE_BUTTON_RIGHT and not _selected_id.is_empty():
		# Right-clicking an enemy attacks it; right-clicking the floor moves there.
		var enemy: String = _character_under(click.position, Combatant.Team.ENEMY)
		if not enemy.is_empty():
			_battle.order_attack(_selected_id, enemy)
		else:
			var ground: Variant = _ground_point_under(click.position)
			if ground is Vector3:
				var spot: Vector3 = ground
				_battle.order_move(_selected_id, Vector2(spot.x, spot.z))
		get_viewport().set_input_as_handled()


## The necromancer if alive, otherwise whoever living comes first in the
## party, or "" if the whole party is dead.
func _first_party_member() -> String:
	var necromancer: Combatant = _battle.combatant("necromancer")
	if necromancer != null and necromancer.is_alive():
		return "necromancer"
	for member: Combatant in _battle.combatants():
		if member.team == Combatant.Team.PARTY and member.is_alive():
			return member.id
	return ""


func _select(id: String) -> void:
	_selected_id = id
	for view: CharacterView in _views:
		view.set_selected(view.combatant_id == id)


## Draws a short beam for every attack made since the last frame. Close-up
## blows get a beam too, so every attack can be seen.
func _draw_new_attacks() -> void:
	for attacker: Combatant in _battle.combatants():
		if attacker.last_attack_tick == _seen_attack_ticks.get(attacker.id, -1):
			continue
		_seen_attack_ticks[attacker.id] = attacker.last_attack_tick
		var target_view: CharacterView = _view_of(attacker.last_attack_target_id)
		var attacker_view: CharacterView = _view_of(attacker.id)
		if target_view == null or attacker_view == null:
			continue
		var colour: Color = Color(0.75, 0.45, 1.0) if attacker.team == Combatant.Team.PARTY \
			else Color(1.0, 0.55, 0.3)
		_add_beam(attacker_view.chest_point(), target_view.chest_point(), colour)


func _add_beam(from: Vector3, to: Vector3, colour: Color) -> void:
	var length: float = from.distance_to(to)
	if length < 0.01:
		return
	var rod := BoxMesh.new()
	rod.size = Vector3(0.06, 0.06, length)
	var paint := StandardMaterial3D.new()
	paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	paint.albedo_color = colour
	rod.material = paint
	var beam := MeshInstance3D.new()
	beam.mesh = rod
	add_child(beam)
	beam.look_at_from_position((from + to) / 2.0, to, Vector3.UP)
	get_tree().create_timer(BEAM_SECONDS).timeout.connect(beam.queue_free)


## The player sees what any of the party can see: an enemy no party member can
## see is not drawn and cannot be clicked. Bodies of the dead stay drawn.
func _hide_unseen_enemies() -> void:
	for view: CharacterView in _views:
		var member: Combatant = _battle.combatant(view.combatant_id)
		if member.team == Combatant.Team.ENEMY:
			view.visible = not member.is_alive() or _battle.seen_by_party(member.id)


func _show_selected_target() -> void:
	var selected: Combatant = _battle.combatant(_selected_id)
	var target: Combatant = null
	if selected != null and selected.is_alive() and not selected.target_id.is_empty():
		target = _battle.combatant(selected.target_id)
	_target_ring.visible = target != null and target.is_alive() and _view_of(target.id).visible
	if _target_ring.visible:
		var view: CharacterView = _view_of(target.id)
		_target_ring.global_position = view.foot_point() + Vector3(0, 0.04, 0)


## Shows the selected character's attacks along the bottom of the screen, with
## the chosen one marked.
func _show_attack_choice() -> void:
	var selected: Combatant = _battle.combatant(_selected_id)
	if selected == null:
		_attack_label.text = ""
		return
	var parts: Array[String] = []
	for number: int in range(selected.attacks.size()):
		var attack_name: String = selected.attacks[number].attack_name
		if number == selected.chosen_attack:
			parts.append("[ %d: %s ]" % [number + 1, attack_name])
		else:
			parts.append("  %d: %s  " % [number + 1, attack_name])
	_attack_label.text = "%s    %s" % [selected.display_name, "   ".join(parts)]


func _view_of(id: String) -> CharacterView:
	for view: CharacterView in _views:
		if view.combatant_id == id:
			return view
	return null


## The id of the living character of a team drawn under this screen point, or
## "" if none.
func _character_under(screen_point: Vector2, team: Combatant.Team) -> String:
	var best_id: String = ""
	var best_distance: float = INF
	for view: CharacterView in _views:
		var member: Combatant = _battle.combatant(view.combatant_id)
		if member.team != team or not member.is_alive() or not view.visible:
			continue
		var foot: Vector2 = _camera.unproject_position(view.foot_point())
		var head: Vector2 = _camera.unproject_position(view.head_point())
		var side: Vector2 = _camera.unproject_position(
			view.foot_point() + _camera.global_transform.basis.x * BattleSetup.BODY_RADIUS)
		var reach: float = foot.distance_to(side) + CLICK_SLACK_PIXELS
		var distance: float = Geometry2D.get_closest_point_to_segment(screen_point, foot, head) \
			.distance_to(screen_point)
		if distance <= reach and distance < best_distance:
			best_distance = distance
			best_id = member.id
	return best_id


## The point on the floor under this screen point, or null if there is none.
func _ground_point_under(screen_point: Vector2) -> Variant:
	var origin: Vector3 = _camera.project_ray_origin(screen_point)
	var direction: Vector3 = _camera.project_ray_normal(screen_point)
	return Plane(Vector3.UP, 0.0).intersects_ray(origin, direction)
