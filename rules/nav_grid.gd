class_name NavGrid
extends RefCounted
## Finds walking routes around walls and obstacles in a rectangular room.
## The room is centred on 0, 0. Characters are treated as circles of
## body_radius, so routes keep that far from every wall.

## Size of one square of the route-finding grid, in metres.
const CELL_SIZE: float = 0.5

var _half_width: float = 0.0
var _half_depth: float = 0.0
var _radius: float = 0.0
## Obstacles grown by the body radius: a character's centre may not enter them.
var _blocked: Array[Rect2] = []
var _columns: int = 0
var _rows: int = 0
var _astar: AStarGrid2D = AStarGrid2D.new()


func _init(room_width: float, room_depth: float, obstacles: Array[Rect2],
		body_radius: float) -> void:
	_half_width = room_width / 2.0
	_half_depth = room_depth / 2.0
	_radius = body_radius
	for obstacle: Rect2 in obstacles:
		_blocked.append(obstacle.grow(body_radius))
	_columns = ceili(room_width / CELL_SIZE)
	_rows = ceili(room_depth / CELL_SIZE)
	_astar.region = Rect2i(0, 0, _columns, _rows)
	_astar.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	_astar.update()
	for column: int in range(_columns):
		for row: int in range(_rows):
			var cell := Vector2i(column, row)
			if not is_walkable(_cell_centre(cell)):
				_astar.set_point_solid(cell, true)


## Whether a character's centre can stand at this point.
func is_walkable(point: Vector2) -> bool:
	if absf(point.x) > _half_width - _radius or absf(point.y) > _half_depth - _radius:
		return false
	for area: Rect2 in _blocked:
		if area.has_point(point):
			return false
	return true


## Whether a character can walk in a straight line from a to b.
func is_clear_line(a: Vector2, b: Vector2) -> bool:
	var steps: int = maxi(ceili(a.distance_to(b) / (CELL_SIZE * 0.25)), 1)
	for step: int in range(steps + 1):
		if not is_walkable(a.lerp(b, float(step) / steps)):
			return false
	return true


## The points to walk through to get from one place to another, not including
## the starting point. If the target cannot be stood on (inside a wall, say),
## or cannot be reached, the route ends as close as the character can get.
func find_path(from: Vector2, to: Vector2) -> Array[Vector2]:
	var points: Array[Vector2] = []
	var start: Vector2i = _nearest_open_cell(from)
	var goal: Vector2i = _nearest_open_cell(to)
	if start.x < 0 or goal.x < 0:
		return points
	# A partial path ends as close as the walls allow when the goal is cut off.
	var cells: Array[Vector2i] = _astar.get_id_path(start, goal, true)
	for cell: Vector2i in cells:
		points.append(_cell_centre(cell))
	if points.is_empty():
		return points
	if is_walkable(to) and is_clear_line(points[points.size() - 1], to):
		points[points.size() - 1] = to
	return _straighten(from, points)


## Cuts out zig-zags: from each point, jump to the furthest later point that
## can be reached in a straight line.
func _straighten(from: Vector2, points: Array[Vector2]) -> Array[Vector2]:
	var result: Array[Vector2] = []
	var anchor: Vector2 = from
	var index: int = 0
	while index < points.size():
		var furthest: int = index
		for later: int in range(index + 1, points.size()):
			if is_clear_line(anchor, points[later]):
				furthest = later
		result.append(points[furthest])
		anchor = points[furthest]
		index = furthest + 1
	return result


func _cell_centre(cell: Vector2i) -> Vector2:
	return Vector2(
		-_half_width + (cell.x + 0.5) * CELL_SIZE,
		-_half_depth + (cell.y + 0.5) * CELL_SIZE)


## The open grid square nearest to a point, or (-1, -1) if there is none.
func _nearest_open_cell(point: Vector2) -> Vector2i:
	var cell := Vector2i(
		clampi(floori((point.x + _half_width) / CELL_SIZE), 0, _columns - 1),
		clampi(floori((point.y + _half_depth) / CELL_SIZE), 0, _rows - 1))
	if not _astar.is_point_solid(cell):
		return cell
	var best := Vector2i(-1, -1)
	var best_distance: float = INF
	for column: int in range(_columns):
		for row: int in range(_rows):
			var candidate := Vector2i(column, row)
			if _astar.is_point_solid(candidate):
				continue
			var distance: float = _cell_centre(candidate).distance_squared_to(point)
			if distance < best_distance:
				best_distance = distance
				best = candidate
	return best
