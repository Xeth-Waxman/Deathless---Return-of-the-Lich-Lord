extends GutTest
## The turn clock that every timed rule is counted in.


func test_a_turn_lasts_five_seconds() -> void:
	var clock := TurnClock.new()
	clock.advance(TurnClock.TICKS_PER_TURN)
	assert_eq(clock.completed_turns(), 1)
	assert_almost_eq(clock.elapsed_seconds(), 5.0, 0.0001)


func test_the_clock_starts_at_zero() -> void:
	var clock := TurnClock.new()
	assert_eq(clock.total_ticks(), 0)
	assert_eq(clock.completed_turns(), 0)
	assert_almost_eq(clock.elapsed_seconds(), 0.0, 0.0001)


func test_a_turn_only_counts_once_all_of_its_ticks_have_passed() -> void:
	var clock := TurnClock.new()
	clock.advance(TurnClock.TICKS_PER_TURN - 1)
	assert_eq(clock.completed_turns(), 0, "One tick short of a turn is not a turn.")
	assert_eq(clock.ticks_into_current_turn(), TurnClock.TICKS_PER_TURN - 1)
	clock.advance(1)
	assert_eq(clock.completed_turns(), 1)
	assert_eq(clock.ticks_into_current_turn(), 0)


func test_three_turns_last_fifteen_seconds() -> void:
	var clock := TurnClock.new()
	clock.advance(TurnClock.ticks_in_turns(3))
	assert_eq(clock.completed_turns(), 3)
	assert_almost_eq(clock.elapsed_seconds(), 15.0, 0.0001)


func test_advancing_in_small_steps_gives_the_same_time_as_one_big_step() -> void:
	var stepped := TurnClock.new()
	var ticks: int = TurnClock.ticks_in_turns(3) + 7
	for i: int in range(ticks):
		stepped.advance(1)
	var jumped := TurnClock.new()
	jumped.advance(ticks)
	assert_eq(stepped.total_ticks(), jumped.total_ticks())
	assert_eq(stepped.completed_turns(), 3)
	assert_eq(stepped.ticks_into_current_turn(), 7)


func test_the_clock_cannot_be_moved_backwards() -> void:
	var clock := TurnClock.new()
	clock.advance(12)
	clock.advance(-5)
	assert_push_error("cannot move backwards")
	assert_eq(clock.total_ticks(), 12)


func test_the_clock_can_be_saved_and_restored_exactly() -> void:
	var clock := TurnClock.new()
	var ticks: int = TurnClock.ticks_in_turns(2) + 3
	clock.advance(ticks)
	var restored: TurnClock = TurnClock.from_dict(clock.to_dict())
	assert_eq(restored.total_ticks(), ticks)
	assert_eq(restored.completed_turns(), 2)
	assert_eq(restored.ticks_into_current_turn(), 3)


func test_a_saved_clock_with_negative_time_restores_at_zero() -> void:
	var restored: TurnClock = TurnClock.from_dict({"total_ticks": -4})
	assert_eq(restored.total_ticks(), 0)
