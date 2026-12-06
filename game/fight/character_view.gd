class_name CharacterView
extends Node3D
## Draws one combatant as a coloured capsule with its name and race above it,
## a ring under it when selected, and a marker where it is walking to.
## It only shows the rules' state; it never changes it.

const HEIGHT: float = 1.8

var combatant_id: String = ""
var _body: MeshInstance3D = MeshInstance3D.new()
var _label: Label3D = Label3D.new()
var _ring: MeshInstance3D = MeshInstance3D.new()
var _marker: MeshInstance3D = MeshInstance3D.new()
## Where the character stood before the rules' latest step. The drawing glides
## from here to the rules' position, so movement looks smooth even though the
## rules move in small jumps.
var _step_start: Vector2 = Vector2.ZERO


func setup(combatant: Combatant, colour: Color) -> void:
	combatant_id = combatant.id
	_step_start = combatant.position
	name = combatant.id

	var capsule := CapsuleMesh.new()
	capsule.radius = BattleSetup.BODY_RADIUS
	capsule.height = HEIGHT
	var skin := StandardMaterial3D.new()
	skin.albedo_color = colour
	skin.roughness = 0.6
	capsule.material = skin
	_body.mesh = capsule
	_body.position.y = HEIGHT / 2.0
	add_child(_body)

	_label.text = "%s\n%s" % [combatant.display_name, Races.display_name(combatant.race)]
	_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_label.no_depth_test = true
	_label.font_size = 32
	_label.outline_size = 10
	_label.pixel_size = 0.01
	_label.modulate = Color(1, 1, 1) if combatant.team == Combatant.Team.PARTY \
		else Color(1, 0.75, 0.7)
	_label.position.y = HEIGHT + 0.6
	add_child(_label)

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


func set_selected(selected: bool) -> void:
	_ring.visible = selected


## The top and bottom of the body, for working out what the mouse is over.
func head_point() -> Vector3:
	return global_position + Vector3(0, HEIGHT, 0)


func foot_point() -> Vector3:
	return global_position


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
