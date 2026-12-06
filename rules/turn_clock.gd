class_name TurnClock
extends RefCounted
## The rules' clock. Time is counted in whole ticks, never in floating-point
## seconds, so every fight plays out identically when replayed.
##
## A turn is 5 seconds of real-time play (game design document, "Fallen
## companions"; build plan, "A turn clock under real time"). Each turn is split
## into smaller ticks for movement and animation. Durations, cooldowns and the
## knock-out window are counted in turns.
##
## The rules never read real time. The visible game measures real time and
## tells the clock how many ticks have passed.

const SECONDS_PER_TURN: float = 5.0
## Builder's choice, not a design decision: tenth-of-a-second ticks, small
## enough that movement looks smooth. Safe to change; nothing outside this file
## should assume the number.
const TICKS_PER_TURN: int = 50
const SECONDS_PER_TICK: float = SECONDS_PER_TURN / TICKS_PER_TURN

var _total_ticks: int = 0


## Moves the clock forward. The clock never runs backwards, so a negative
## count is refused and changes nothing.
func advance(ticks: int) -> void:
	if ticks < 0:
		push_error("TurnClock cannot move backwards (asked for %d ticks)." % ticks)
		return
	_total_ticks += ticks


## Every tick that has passed since the clock started.
func total_ticks() -> int:
	return _total_ticks


## How many whole turns have been completed. A turn counts only once all of
## its ticks have passed.
func completed_turns() -> int:
	return _total_ticks / TICKS_PER_TURN


## How many ticks have passed in the turn that is under way.
func ticks_into_current_turn() -> int:
	return _total_ticks % TICKS_PER_TURN


## Game time that has passed, in seconds. For display only; rules count ticks.
func elapsed_seconds() -> float:
	return _total_ticks * SECONDS_PER_TICK


## How many ticks a span of whole turns lasts.
static func ticks_in_turns(turns: int) -> int:
	return turns * TICKS_PER_TURN


## The clock's state, as plain data that can be saved.
func to_dict() -> Dictionary:
	return {"total_ticks": _total_ticks}


## Rebuilds a clock from saved data.
static func from_dict(data: Dictionary) -> TurnClock:
	var clock := TurnClock.new()
	var saved_ticks: int = int(data.get("total_ticks", 0))
	clock._total_ticks = maxi(saved_ticks, 0)
	return clock
