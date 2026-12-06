class_name CharacterView
extends Node3D
## Draws one combatant as a coloured capsule with its name, race and a health
## bar above it, a ring under it when selected, and a marker where it is
## walking to. It flashes when hit and lies down when dead. Where a wall or
## block hides a living character, their outline shows through it. It only
## shows the rules' state; it never changes it.

const BAR_WIDTH: float = 1.0
const BAR_HEIGHT: float = 0.12
## How long a hit flash lasts, in seconds of real time.
const FLASH_SECONDS: float = 0.15
## How long "Interrupted!" stays up, in seconds of real time.
const INTERRUPT_SECONDS: float = 0.8

var combatant_id: String = ""
## How tall the character is drawn: their height in the rules, in metres.
var _height: float = 1.8
var _colour: Color = Color.WHITE
var _skin: StandardMaterial3D = StandardMaterial3D.new()
## Drawn only where something stands in front of the body, so a character
## behind a wall still shows (and can be clicked) as a see-through outline.
var _hidden_outline: StandardMaterial3D = StandardMaterial3D.new()
var _body: MeshInstance3D = MeshInstance3D.new()
var _label: Label3D = Label3D.new()
var _ring: MeshInstance3D = MeshInstance3D.new()
var _marker: MeshInstance3D = MeshInstance3D.new()
var _bar: Node3D = Node3D.new()
var _bar_fill: MeshInstance3D = MeshInstance3D.new()
## A purple bar under the health bar that fills while a cast is under way.
var _cast_bar: Node3D = Node3D.new()
var _cast_fill: MeshInstance3D = MeshInstance3D.new()
## "Interrupted!", shown briefly when a hit breaks a cast.
var _interrupt_label: Label3D = Label3D.new()
var _seen_interrupt_tick: int = -1
var _interrupt_left: float = 0.0
## Where the character stood before the rules' latest step. The drawing glides
## from here to the rules' position, so movement looks smooth even though the
## rules move in small jumps.
var _step_start: Vector2 = Vector2.ZERO
var _seen_hit_tick: int = -1
var _flash_left: float = 0.0
var _shown_dead: bool = false
var _name_text: String = ""


func setup(combatant: Combatant, colour: Color) -> void:
	combatant_id = combatant.id
	name = combatant.id
	_colour = colour
	_step_start = combatant.position
	_seen_hit_tick = combatant.last_hit_tick
	_seen_interrupt_tick = combatant.last_interrupt_tick
	_height = combatant.height

	var capsule := CapsuleMesh.new()
	capsule.radius = BattleSetup.BODY_RADIUS
	capsule.height = _height
	_skin.albedo_color = colour
	_skin.roughness = 0.6
	_hidden_outline.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_hidden_outline.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_hidden_outline.depth_test = BaseMaterial3D.DEPTH_TEST_INVERTED
	_hidden_outline.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	_hidden_outline.albedo_color = Color(colour.lightened(0.3), 0.55) \
		if combatant.team == Combatant.Team.PARTY else Color(1.0, 0.3, 0.25, 0.6)
	_skin.next_pass = _hidden_outline
	capsule.material = _skin
	_body.mesh = capsule
	_body.position.y = _height / 2.0
	add_child(_body)

	_name_text = "%s\n%s, %s" % [combatant.display_name, Races.display_name(combatant.race),
		feet_and_inches(combatant.height)]
	_label.text = _name_text
	_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_label.no_depth_test = true
	_label.font_size = 24
	_label.outline_size = 8
	_label.pixel_size = 0.01
	_label.modulate = Color(1, 1, 1) if combatant.team == Combatant.Team.PARTY \
		else Color(1, 0.75, 0.7)
	_label.position.y = _height + 0.8
	add_child(_label)

	_bar.position.y = _height + 0.3
	add_child(_bar)
	var bar_back := MeshInstance3D.new()
	bar_back.mesh = _quad(Vector2(BAR_WIDTH + 0.06, BAR_HEIGHT + 0.06), Color(0, 0, 0, 0.7))
	_bar.add_child(bar_back)
	var fill_colour: Color = Color(0.3, 0.85, 0.35) if combatant.team == Combatant.Team.PARTY \
		else Color(0.9, 0.25, 0.2)
	_bar_fill.mesh = _quad(Vector2(BAR_WIDTH, BAR_HEIGHT), fill_colour, 2)
	_bar_fill.position.z = 0.01
	_bar.add_child(_bar_fill)

	_cast_bar.position.y = -0.18
	_cast_bar.visible = false
	_bar.add_child(_cast_bar)
	var cast_back := MeshInstance3D.new()
	cast_back.mesh = _quad(Vector2(BAR_WIDTH + 0.06, BAR_HEIGHT * 0.7 + 0.06), Color(0, 0, 0, 0.7))
	_cast_bar.add_child(cast_back)
	_cast_fill.mesh = _quad(Vector2(BAR_WIDTH, BAR_HEIGHT * 0.7), Color(0.7, 0.4, 1.0), 2)
	_cast_fill.position.z = 0.01
	_cast_bar.add_child(_cast_fill)

	_interrupt_label.text = "Interrupted!"
	_interrupt_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_interrupt_label.no_depth_test = true
	_interrupt_label.font_size = 28
	_interrupt_label.outline_size = 8
	_interrupt_label.pixel_size = 0.01
	_interrupt_label.modulate = Color(1.0, 0.85, 0.3)
	_interrupt_label.position.y = _height + 1.45
	_interrupt_label.visible = false
	add_child(_interrupt_label)

	_ring.mesh = _flat_ring(BattleSetup.BODY_RADIUS + 0.05, BattleSetup.BODY_RADIUS + 0.2,
		Color(1.0, 0.85, 0.3))
	_ring.position.y = 0.03
	_ring.visible = false
	add_child(_ring)

	_marker.mesh = _flat_ring(0.15, 0.3, Color(1.0, 0.85, 0.3, 0.8))
	_marker.top_level = true
	_marker.visible = false
	add_child(_marker)


## Call just before the rules take a step, with where the character stands now.
func begin_step(combatant: Combatant) -> void:
	_step_start = combatant.position


## Moves the drawing to match the rules. The drawing is placed step_progress
## of the way (0 to 1) from where the character stood before the rules' latest
## step to where the rules have them now. step_progress is the real time that
## has passed since that step, as a share of one step.
func sync(combatant: Combatant, step_progress: float = 1.0) -> void:
	var shown: Vector2 = _step_start.lerp(combatant.position, clampf(step_progress, 0.0, 1.0))
	position = Vector3(shown.x, 0.0, shown.y)
	var target: Vector2 = combatant.destination()
	_marker.global_position = Vector3(target.x, 0.03, target.y)
	_marker.visible = _ring.visible and combatant.is_moving()

	var share: float = float(combatant.health) / maxf(combatant.max_health, 1)
	_bar_fill.scale.x = maxf(share, 0.001)
	_bar_fill.position.x = -BAR_WIDTH * (1.0 - share) / 2.0
	var camera: Camera3D = get_viewport().get_camera_3d() if is_inside_tree() else null
	if camera != null:
		_bar.global_basis = camera.global_basis

	var attack: Attack = combatant.current_attack()
	_cast_bar.visible = combatant.is_casting() and attack.cast_ticks > 0
	if _cast_bar.visible:
		var done: float = 1.0 - float(combatant.casting_left) / attack.cast_ticks
		_cast_fill.scale.x = maxf(done, 0.001)
		_cast_fill.position.x = -BAR_WIDTH * (1.0 - done) / 2.0
	if combatant.last_interrupt_tick != _seen_interrupt_tick:
		_seen_interrupt_tick = combatant.last_interrupt_tick
		_interrupt_left = INTERRUPT_SECONDS

	if combatant.last_hit_tick != _seen_hit_tick:
		_seen_hit_tick = combatant.last_hit_tick
		_flash_left = FLASH_SECONDS
	if not combatant.is_alive() and not _shown_dead:
		_show_dead()


## Fades the hit flash as real time passes.
func _process(delta: float) -> void:
	_flash_left = maxf(_flash_left - delta, 0.0)
	_interrupt_left = maxf(_interrupt_left - delta, 0.0)
	_interrupt_label.visible = _interrupt_left > 0.0 and not _shown_dead
	var flash: float = _flash_left / FLASH_SECONDS
	_skin.albedo_color = _colour.lerp(Color.WHITE, flash * 0.8)


func _show_dead() -> void:
	_shown_dead = true
	_skin.next_pass = null
	_colour = _colour.darkened(0.55)
	_body.rotation.z = PI / 2.0
	_body.position.y = BattleSetup.BODY_RADIUS
	_bar.visible = false
	_ring.visible = false
	_marker.visible = false
	_label.text = _name_text + "\n(dead)"
	_label.position.y = 1.4
	_label.modulate.a = 0.6


## A height in metres as the player reads it, such as 6'1".
static func feet_and_inches(metres: float) -> String:
	var inches: int = roundi(metres / 0.0254)
	return "%d'%d\"" % [inches / 12, inches % 12]


func is_shown_dead() -> bool:
	return _shown_dead


## Whether the character's outline would show through a wall or block in front
## of them. Only the living show one, since only they can be clicked.
func shows_outline_through_walls() -> bool:
	return _skin.next_pass == _hidden_outline \
		and _hidden_outline.depth_test == BaseMaterial3D.DEPTH_TEST_INVERTED


func set_selected(selected: bool) -> void:
	_ring.visible = selected and not _shown_dead


## The top and bottom of the body, for working out what the mouse is over.
func head_point() -> Vector3:
	return global_position + Vector3(0, _height if not _shown_dead else BattleSetup.BODY_RADIUS, 0)


func foot_point() -> Vector3:
	return global_position


## The middle of the body, where attacks are drawn to and from.
func chest_point() -> Vector3:
	return global_position + Vector3(0, _height * 0.6 if not _shown_dead else 0.3, 0)


static func _quad(size: Vector2, colour: Color, layer: int = 1) -> QuadMesh:
	var quad := QuadMesh.new()
	quad.size = size
	var paint := StandardMaterial3D.new()
	paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	paint.albedo_color = colour
	paint.no_depth_test = true
	paint.render_priority = layer
	if colour.a < 1.0:
		paint.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	quad.material = paint
	return quad


static func _flat_ring(inner: float, outer: float, colour: Color) -> TorusMesh:
	var ring := TorusMesh.new()
	ring.inner_radius = inner
	ring.outer_radius = outer
	ring.rings = 32
	ring.ring_segments = 4
	var paint := StandardMaterial3D.new()
	paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	paint.albedo_color = colour
	if colour.a < 1.0:
		paint.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	ring.material = paint
	return ring
