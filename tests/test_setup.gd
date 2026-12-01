extends GutTest
## Proves the test framework is installed and runs from the command line.


func test_the_test_framework_runs_and_a_passing_check_passes() -> void:
	var total: int = 1 + 1
	assert_eq(total, 2, "One plus one should be two.")
