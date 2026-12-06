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

@onready var _camera: IsoCamera = $Camera
@onready var _clock_label: Label = $Hud/ClockLabel
@onready var _pause_label: Label = $Hud/PauseLabel

var _battle: Battle
var _views: Array[CharacterView] = []
var _selected_id: String = ""
var _unspent_seconds: float = 0.0


func _ready() -> void:
	var setup: BattleSetup = BattleSetup.parse(ContentFiles.load_json(ContentFiles.FIRST_FIGHT))
	if not setup.is_valid():
		push_error("The first fight's layout has problems: %s" % "; ".join(setup.errors))
		return
	_battle = Battle.start(setup)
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
	var click := event as InputEventMouseButton
	if click == null or not click.pressed:
		return
	if click.button_index == MOUSE_BUTTON_LEFT:
		# A click that hits no party member keeps the current selection.
		var clicked: String = _party_member_under(click.position)
		if not clicked.is_empty():
			_select(clicked)
		get_viewport().set_input_as_handled()
	elif click.button_index == MOUSE_BUTTON_RIGHT and not _selected_id.is_empty():
		var ground: Variant = _ground_point_under(click.position)
		if ground is Vector3:
			var spot: Vector3 = ground
			_battle.order_move(_selected_id, Vector2(spot.x, spot.z))
		get_viewport().set_input_as_handled()


## The necromancer if present, otherwise whoever comes first in the party.
func _first_party_member() -> String:
	if _battle.combatant("necromancer") != null:
		return "necromancer"
	for member: Combatant in _battle.combatants():
		if member.team == Combatant.Team.PARTY:
			return member.id
	return ""


func _select(id: String) -> void:
	_selected_id = id
	for view: CharacterView in _views:
		view.set_selected(view.combatant_id == id)


## The id of the party member drawn under this screen point, or "" if none.
func _party_member_under(screen_point: Vector2) -> String:
	var best_id: String = ""
	var best_distance: float = INF
	for view: CharacterView in _views:
		var member: Combatant = _battle.combatant(view.combatant_id)
		if member.team != Combatant.Team.PARTY:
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
