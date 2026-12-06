class_name RoomView
extends Node3D
## Draws a fight's room from its layout: the floor, the outer walls and the
## obstacles inside.

const WALL_HEIGHT: float = 1.0
const WALL_THICKNESS: float = 0.4
const OBSTACLE_HEIGHT: float = 1.4


func build(setup: BattleSetup) -> void:
	var width: float = setup.room_width
	var depth: float = setup.room_depth
	var floor_paint: StandardMaterial3D = _paint(Color(0.42, 0.42, 0.44))
	var wall_paint: StandardMaterial3D = _paint(Color(0.3, 0.29, 0.32))
	var obstacle_paint: StandardMaterial3D = _paint(Color(0.24, 0.23, 0.27))

	_box(Vector3(width, 0.2, depth), Vector3(0, -0.1, 0), floor_paint)
	var outer_x: float = width / 2.0 + WALL_THICKNESS / 2.0
	var outer_z: float = depth / 2.0 + WALL_THICKNESS / 2.0
	var long_x: float = width + WALL_THICKNESS * 2.0
	_box(Vector3(long_x, WALL_HEIGHT, WALL_THICKNESS), Vector3(0, WALL_HEIGHT / 2.0, -outer_z), wall_paint)
	_box(Vector3(long_x, WALL_HEIGHT, WALL_THICKNESS), Vector3(0, WALL_HEIGHT / 2.0, outer_z), wall_paint)
	_box(Vector3(WALL_THICKNESS, WALL_HEIGHT, depth), Vector3(-outer_x, WALL_HEIGHT / 2.0, 0), wall_paint)
	_box(Vector3(WALL_THICKNESS, WALL_HEIGHT, depth), Vector3(outer_x, WALL_HEIGHT / 2.0, 0), wall_paint)

	for obstacle: Rect2 in setup.obstacles:
		var centre: Vector2 = obstacle.get_center()
		_box(Vector3(obstacle.size.x, OBSTACLE_HEIGHT, obstacle.size.y),
			Vector3(centre.x, OBSTACLE_HEIGHT / 2.0, centre.y), obstacle_paint)


func _box(size: Vector3, where: Vector3, paint: StandardMaterial3D) -> void:
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh.material = paint
	var shape := MeshInstance3D.new()
	shape.mesh = mesh
	shape.position = where
	add_child(shape)


static func _paint(colour: Color) -> StandardMaterial3D:
	var paint := StandardMaterial3D.new()
	paint.albedo_color = colour
	paint.roughness = 0.9
	return paint
