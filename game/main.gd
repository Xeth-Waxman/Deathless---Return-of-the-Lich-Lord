extends Node3D
## Milestone 0: an empty room seen from the fixed isometric camera.
## Shows the rules' turn clock ticking, so the clock can be watched working.
## This script only measures real time and tells the rules how many ticks
## passed; all timing rules live in rules/turn_clock.gd.

@onready var _clock_label: Label = $Hud/ClockLabel

var _clock: TurnClock = TurnClock.new()
var _unspent_seconds: float = 0.0


func _process(delta: float) -> void:
	_unspent_seconds += delta
	var ticks: int = floori(_unspent_seconds / TurnClock.SECONDS_PER_TICK)
	if ticks > 0:
		_unspent_seconds -= ticks * TurnClock.SECONDS_PER_TICK
		_clock.advance(ticks)
	_clock_label.text = "Turns completed: %d   (%.1f seconds)\nTick %d of %d in the current turn" % [
		_clock.completed_turns(),
		_clock.elapsed_seconds(),
		_clock.ticks_into_current_turn() + 1,
		TurnClock.TICKS_PER_TURN,
	]
