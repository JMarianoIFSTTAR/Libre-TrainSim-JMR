class_name TestKvbOnboard
extends GdUnitTestSuite

## Unit tests for the on-board model (KVB-REQ-ARC-005..008, BRD-001..006,
## docs/Kvb/spec-kvb.md section 4). KvbOnboard is a pure RefCounted model,
## so every case runs headless.

func test_default_step_is_0_1_s() -> void:
	assert_float(KvbOnboard.DEFAULT_STEP_S).is_equal(0.1)


func test_step_advances_clock_and_odometer() -> void:
	## KVB-REQ-ARC-007 / BRD-004: odometer integrates speed x step.
	var o := KvbOnboard.new(0.5)
	o.speed_mps = 5.0  ## previous-step speed so acceleration is 0.
	o.step(5.0)
	assert_float(o.time_s).is_equal_approx(0.5, 1e-6)
	assert_float(o.odometer_m).is_equal_approx(2.5, 1e-6)
	assert_float(o.acceleration_mps2).is_zero()


func test_step_computes_acceleration() -> void:
	var o := KvbOnboard.new(0.1)
	o.speed_mps = 0.0
	o.step(10.0)
	assert_float(o.acceleration_mps2).is_equal_approx(100.0, 1e-3)


func test_accept_reading_resets_odometer() -> void:
	## BRD-002/004: reading a POI resets the distance used by the deceleration
	## check.
	var o := KvbOnboard.new(0.5)
	o.speed_mps = 5.0
	o.step(5.0)  ## 2.5 m travelled
	o.accept_reading("P1", 5.0)
	assert_str(o.last_poi_id).is_equal("P1")
	assert_float(o.odometer_m).is_zero()
	assert_float(o.distance_since_reading_m()).is_zero()


func test_duplicate_reading_rejected() -> void:
	## BRD-001/002: the same POI read within 2 steps must not be consumed twice.
	var o := KvbOnboard.new(0.1)
	o.accept_reading("P1", 10.0)
	var first_time := o.last_read_time_s
	o.accept_reading("P1", 10.0)  ## immediate duplicate.
	assert_float(o.last_read_time_s).is_equal_approx(first_time, 1e-6)
	## After 3 steps (3 * step > 2 * step) a re-read is a new reading.
	o.speed_mps = 10.0
	o.step(10.0)
	o.step(10.0)
	o.step(10.0)
	o.accept_reading("P1", 10.0)
	assert_float(o.last_read_time_s).is_greater(first_time)


func test_slide_detected_on_implausible_acceleration() -> void:
	## BRD-005: |a| > 5 m/s² marks a slide with a 2 s rejection window.
	## The window is set to 2.0 then immediately consumed by decr. of one step
	## in the same `step()` call, so the observable value is 2.0 - step_s.
	var o := KvbOnboard.new(0.1)
	o.speed_mps = 0.0
	o.step(15.0)  ## a = 150 m/s².
	assert_bool(o.is_sliding()).is_true()
	assert_float(o.slide_rejection_window_s).is_equal_approx(2.0 - o.step_s, 1e-6)


func test_steady_drive_is_not_sliding() -> void:
	var o := KvbOnboard.new(0.1)
	o.speed_mps = 10.0
	o.step(10.0)  ## a = 0.
	assert_bool(o.is_sliding()).is_false()


func test_brake_reaction_time_scales_with_class() -> void:
	## BRD-003: freight reacts slower, EMU faster than the length-based base.
	var base_o := KvbOnboard.new()
	base_o.train_data.train_class = KvbTypes.KvbTrainClass.VOYAGEUR
	var base := base_o.brake_reaction_time_s()
	var emu := KvbOnboard.new()
	emu.train_data.train_class = KvbTypes.KvbTrainClass.AUTOMOTRICE
	var freight := KvbOnboard.new()
	freight.train_data.train_class = KvbTypes.KvbTrainClass.MARCHANDISE
	assert_float(emu.brake_reaction_time_s()).is_less(base)
	assert_float(freight.brake_reaction_time_s()).is_greater(base)
	assert_float(base).is_greater_equal(0.6)
	assert_float(base).is_less_equal(1.6)


func test_brake_reaction_time_length_capped() -> void:
	## BRD-003: length maps linearly into [0.6, 1.6] s (didactic mapping).
	var short := KvbOnboard.new()
	short.train_data.length_m = 80.0
	var long := KvbOnboard.new()
	long.train_data.length_m = 1000.0
	assert_float(short.brake_reaction_time_s()).is_less(long.brake_reaction_time_s())
	assert_float(long.brake_reaction_time_s()).is_less_equal(1.6)
