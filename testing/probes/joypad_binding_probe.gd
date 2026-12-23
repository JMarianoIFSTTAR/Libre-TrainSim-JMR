extends SceneTree
## Headless proof for the F-TUT-02 gamepad bindings (project.godot).
##
## `pantograph` (key B) and `engine` (key E) previously had no joypad binding,
## so the guided tutorial's first two steps could not be driven by gamepad.
## This probe asserts that the newly added InputEventJoypadButton bindings
## resolve correctly end to end:
##    pantograph -> joy button 8  (Left Stick)
##    engine     -> joy button 9  (Right Stick)
## It injects real InputEventJoypadButton events through Input.parse_input_event
## (the same path a physical controller press takes) and checks that the
## actions register as just-pressed.
##
## Expected console markers (also asserted):
##   PROBE OK  - both new joypad bindings fire under injected events.

enum Phase {
	CHECK_MAP,
	PRESS_PANTOGRAPH,
	CHECK_PANTOGRAPH,
	RELEASE_PANTOGRAPH,
	PRESS_ENGINE,
	CHECK_ENGINE,
	RELEASE_ENGINE,
	DONE,
}

const PANTOGRAPH_BUTTON := 8 ## Left Stick
const ENGINE_BUTTON := 9 ## Right Stick

var phase := Phase.CHECK_MAP
var frames := 0
var phase_frames := 0
var fail_reason := ""

func _get_joy_event(button: int, pressed: bool) -> InputEventJoypadButton:
	var ev := InputEventJoypadButton.new()
	ev.button_index = button
	ev.pressed = pressed
	ev.device = 0 ## first (physical) connected joypad
	return ev

func _physics_process(_delta: float) -> bool:
	frames += 1
	phase_frames += 1
	match phase:
		Phase.CHECK_MAP:
			for action in ["pantograph", "engine"]:
				if not InputMap.has_action(action):
					fail_reason = "action %s missing from InputMap" % action
					phase = Phase.DONE
					return false
			var pbtn: int = -1
			var ebtn: int = -1
			for ev in InputMap.action_get_events("pantograph"):
				if ev is InputEventJoypadButton:
					pbtn = ev.button_index
			for ev in InputMap.action_get_events("engine"):
				if ev is InputEventJoypadButton:
					ebtn = ev.button_index
			print("PROBE INFO map pantograph_joy_btn=%d engine_joy_btn=%d" % [pbtn, ebtn])
			if pbtn != PANTOGRAPH_BUTTON or ebtn != ENGINE_BUTTON:
				fail_reason = "binding mismatch (expect pantograph=%d engine=%d)" % [
					PANTOGRAPH_BUTTON, ENGINE_BUTTON]
				phase = Phase.DONE
				return false
			phase = Phase.PRESS_PANTOGRAPH
			phase_frames = 0

		Phase.PRESS_PANTOGRAPH:
			if phase_frames == 1:
				Input.parse_input_event(_get_joy_event(PANTOGRAPH_BUTTON, true))
			elif phase_frames > 2:
				phase = Phase.CHECK_PANTOGRAPH
				phase_frames = 0

		Phase.CHECK_PANTOGRAPH:
			if Input.is_action_pressed("pantograph"):
				print("PROBE INFO pantograph action pressed from joy %d" % PANTOGRAPH_BUTTON)
				phase = Phase.RELEASE_PANTOGRAPH
				phase_frames = 0
			elif phase_frames > 10:
				fail_reason = "pantograph action did not fire from joy button %d" % PANTOGRAPH_BUTTON
				phase = Phase.DONE

		Phase.RELEASE_PANTOGRAPH:
			if phase_frames == 1:
				Input.parse_input_event(_get_joy_event(PANTOGRAPH_BUTTON, false))
			elif phase_frames > 2:
				phase = Phase.PRESS_ENGINE
				phase_frames = 0

		Phase.PRESS_ENGINE:
			if phase_frames == 1:
				Input.parse_input_event(_get_joy_event(ENGINE_BUTTON, true))
			elif phase_frames > 2:
				phase = Phase.CHECK_ENGINE
				phase_frames = 0

		Phase.CHECK_ENGINE:
			if Input.is_action_pressed("engine"):
				print("PROBE INFO engine action pressed from joy %d" % ENGINE_BUTTON)
				phase = Phase.RELEASE_ENGINE
				phase_frames = 0
			elif phase_frames > 10:
				fail_reason = "engine action did not fire from joy button %d" % ENGINE_BUTTON
				phase = Phase.DONE

		Phase.RELEASE_ENGINE:
			if phase_frames == 1:
				Input.parse_input_event(_get_joy_event(ENGINE_BUTTON, false))
			elif phase_frames > 2:
				phase = Phase.DONE
				phase_frames = 0

		Phase.DONE:
			if fail_reason.is_empty():
				print("PROBE OK")
				quit(0)
			else:
				print("PROBE FAIL: " + fail_reason)
				quit(1)
	return false
