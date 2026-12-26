class_name TestKvbTypes
extends GdUnitTestSuite

## Unit tests for the shared KVB data types
## (KVB-REQ-SOL-002..006, ARC-006, SIM-003, docs/Kvb/spec-kvb.md).
##
## kvb_types.gd is pure data (no engine dependency), so every case here runs
## 100% headless.

func test_telegram_defaults_to_execution_speed_zero() -> void:
	var t := KvbTypes.Telegram.new()
	assert_int(t.kind).is_equal(KvbTypes.KvbTelegramKind.EXECUTION_SPEED)
	assert_float(t.speed_kmh).is_zero()
	assert_bool(t.has_target_profile).is_false()


func test_telegram_zero_crossing_flagged() -> void:
	## A ZERO_CROSSING telegram is always a zero-execution one (KVB-REQ-SOL-002).
	var zc := KvbTypes.Telegram.new(KvbTypes.KvbTelegramKind.ZERO_CROSSING, 0.0)
	assert_bool(zc.is_zero_crossing()).is_true()
	## An execution-speed telegram with speed <= 0 is treated as stop crossing.
	var zero_exec := KvbTypes.Telegram.new(KvbTypes.KvbTelegramKind.EXECUTION_SPEED, 0.0)
	assert_bool(zero_exec.is_zero_crossing()).is_true()
	var neg := KvbTypes.Telegram.new(KvbTypes.KvbTelegramKind.EXECUTION_SPEED, -3.0)
	assert_bool(neg.is_zero_crossing()).is_true()


func test_telegram_positive_speed_not_zero_crossing() -> void:
	var t := KvbTypes.Telegram.new(KvbTypes.KvbTelegramKind.EXECUTION_SPEED, 40.0)
	assert_bool(t.is_zero_crossing()).is_false()
	var target := KvbTypes.Telegram.new(KvbTypes.KvbTelegramKind.TARGET_SPEED, 100.0)
	assert_bool(target.is_zero_crossing()).is_false()


func test_train_data_didactic_defaults() -> void:
	## The didactic defaults (KVB-REQ-GEN-004) must stay explicit so the
	## traceability tables docs/Kvb/traceability.md stay consistent.
	var d := KvbTypes.TrainData.new()
	assert_int(d.train_class).is_equal(KvbTypes.KvbTrainClass.VOYAGEUR)
	assert_float(d.v_max_kmh).is_equal(160.0)
	assert_float(d.length_m).is_equal(200.0)
	assert_float(d.decel_mps2).is_equal(0.8)
	assert_bool(d.has_electropneumatic_brake).is_false()
	assert_float(d.category_speed_limit_kmh).is_equal(160.0)


func test_signal_data_didactic_defaults_and_permissive() -> void:
	var s := KvbTypes.SignalData.new()
	assert_str(s.id).is_empty()
	assert_int(s.kind).is_equal(KvbTypes.KvbSignalKind.CARRE_MANUAL)
	assert_bool(s.aspect_open).is_true()
	assert_float(s.protected_distance_m).is_equal(300.0)
	## KVB-REQ-SOL-004: a carré is never permissive in this model.
	assert_bool(s.is_permissive()).is_false()


func test_balise_data_defaults() -> void:
	var b := KvbTypes.BaliseData.new()
	assert_bool(b.is_switchable).is_false()
	assert_bool(b.fixed_telegram == null).is_true()
	assert_str(b.coder_signal_id).is_empty()
	assert_str(b.poi_id).is_empty()


func test_point_of_info_defaults() -> void:
	var p := KvbTypes.PointOfInfo.new()
	assert_int(p.balise_ids.size()).is_zero()
	assert_str(p.signal_id).is_empty()
	assert_bool(p.profile_for_signal).is_false()


func test_kvb_event_csv_line() -> void:
	## KVB-REQ-SIM-003: the CSV line is pipe-separated with %.3f time. Use a
	## single detail key so key order carries no test assumption.
	var ev := KvbTypes.KvbEvent.new(1.25, "U1", "BRK", {"ctx": 42})
	var line := ev.to_csv_line()
	assert_str(line).is_equal("1.250|U1|BRK|ctx|42")


func test_kvb_event_default_detail() -> void:
	var ev := KvbTypes.KvbEvent.new(0.0, "S1", "READ")
	assert_int(ev.detail.size()).is_zero()
