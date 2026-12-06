class_name Sight
extends RefCounted
## Who can see whom (game design document, "Sight"). Two characters see each
## other when the straight line between their eyes passes over every wall and
## block in the way. Each block has a height, so a block hides only what is
## below its top along that line: where both stand, and how tall each is,
## decides it. The same line is used both ways, so sight is always mutual.


## Whether the line from eyes at one spot (ground point and eye height) to eyes
## at another passes over every block. Each block is a floor area with a
## height, in the same order in both lists.
static func is_clear(from: Vector2, from_eyes: float, to: Vector2, to_eyes: float,
		blocks: Array[Rect2], heights: Array[float]) -> bool:
	for index: int in range(blocks.size()):
		var crossing: Vector2 = _crossing(from, to, blocks[index])
		if crossing.x > crossing.y:
			continue
		# The line rises or falls steadily, so it is lowest over the block at one
		# of the two edges where it crosses.
		var lowest: float = minf(lerpf(from_eyes, to_eyes, crossing.x),
			lerpf(from_eyes, to_eyes, crossing.y))
		if lowest <= heights[index]:
			return false
	return true


## Where, as shares of the way from one point to the other (0 to 1), the
## straight line between them enters and leaves a floor area. If it misses,
## the first share is larger than the second.
static func _crossing(from: Vector2, to: Vector2, area: Rect2) -> Vector2:
	var enter: float = 0.0
	var leave: float = 1.0
	var step: Vector2 = to - from
	for axis: int in range(2):
		var low: float = area.position[axis]
		var high: float = area.end[axis]
		if absf(step[axis]) < 0.000001:
			if from[axis] < low or from[axis] > high:
				return Vector2(1.0, 0.0)
			continue
		var first: float = (low - from[axis]) / step[axis]
		var second: float = (high - from[axis]) / step[axis]
		enter = maxf(enter, minf(first, second))
		leave = minf(leave, maxf(first, second))
	return Vector2(enter, leave)
