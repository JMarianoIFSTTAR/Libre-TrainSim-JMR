extends SceneTree
## Headless probe for the "The Basics" tutorial input chain.
##
## Reproduces the exact menu flow of the F-TUT-02 fiche: loads the Tutorials
## world with the "The Basics" scenario and JFR1_Red, then drives the first
## tutorial steps by injecting the real input actions (pantograph / engine /
## doorClose / doorLeft) through the Input singleton.
##
## The one thing a human tester must do in the live window is dismissed here
## programmatically: every in-game text box pauses the whole tree and must be
## acknowledged (click "Ok"). We close them every frame so the game never
## stays stuck paused.
##
## Expected console markers (also asserted):
##   PROBE OK                    - all four input steps worked.

enum Phase {
	INIT,
	WAIT_SPAWN,
	INFO,
	PRESS_B,
	WAIT_PANTO,
	PRESS_E,
	CHECK_ENGINE,
	PRESS_O,
	CHECK_DOORS,
	PRESS_I,
	CHECK_LEFT_DOOR,
	DONE,
	TAIL,
}

const THE_BASICS := "res://Worlds/Tutorials/scenarios/The Basics.tres"
const WORLD_SCENE := "res://Worlds/Tutorials/Tutorials.tscn"
const TRAIN := "res://Trains/JFR1/JFR1_Red.tscn"
const HOLD_FRAMES := 3 ## frames with the key held before release

var phase := Phase.INIT
var frames := 0
var phase_frames := 0
var root_autoload: Node
var world: Node
var player: Node
var txtbox: Node
var tutorial: Node

var texts_seen: Array[String] = []
var b_pressed := false
var e_pressed := false
var o_pressed := false
var i_pressed := false
var pantograph_up_target := false
var pantograph_rose := false
var engine_started := false
var doors_closed := false
var left_door_opened := false
var fail_reason := ""


func _physics_process(_delta: float) -> bool:
	frames += 1
	phase_frames += 1

	match phase:
		Phase.INIT:
			root_autoload = root.get_node_or_null("/root/Root")
			if root_autoload == null:
				print("PROBE FAIL: /root/Root autoload missing")
				quit(1)
				return false
			root_autoload.current_track = WORLD_SCENE
			root_autoload.current_scenario = THE_BASICS
			root_autoload.selected_route = "Player Route"
			root_autoload.selected_time = 43200
			root_autoload.selected_train = TRAIN
			root_autoload.Editor = false
			root_autoload.scenario_editor = false
			root_autoload.EasyMode = true # fiche: Easy Mode ON
			var world_scene: PackedScene = load(WORLD_SCENE)
			if world_scene == null:
				print("PROBE FAIL: cannot load world scene")
				quit(1)
				return false
			world = world_scene.instantiate()
			root.add_child(world)
			phase = Phase.WAIT_SPAWN
			phase_frames = 0

		Phase.WAIT_SPAWN:
			_dismiss_textbox()
			player = world.get_node_or_null("Players/Player")
			tutorial = world.get_node_or_null("TutorialScript")
			if player != null and phase_frames > 60:
				phase = Phase.INFO
				phase_frames = 0

		Phase.INFO:
			_dismiss_textbox()
			var scenario: Resource = world.current_scenario
			var scenario_ok: bool = scenario == load(THE_BASICS)
			print("PROBE INFO scenario_ok=%s scenario_path=%s" % [
				scenario_ok, scenario.resource_path if scenario != null else "null"])
			print("PROBE INFO ai=%s control_type=%s EasyMode=%s paused=%s game_pause=%s" % [
				player.ai, player.control_type, root_autoload.EasyMode, paused, root_autoload.game_pause])
			print("PROBE INFO step=%s speed=%s pantograph=%s pantographUp=%s engine=%s" % [
				tutorial.step, player.speed, player.pantograph, player.pantographUp, player.engine])
			print("PROBE INFO doors: closed=%s opened=%s" % [
				player.are_doors_closed(), player.are_doors_opened()])
			phase = Phase.PRESS_B
			phase_frames = 0

		Phase.PRESS_B:
			_dismiss_textbox()
			## phase_frames is incremented at the top of this frame, so after a
			## transition it becomes 1 on the first frame: press at == 1.
			if phase_frames == 1:
				_input_action("pantograph", true)
				print("PROBE DEBUG t0 press pantograph: just=%s pressed=%s action=%s" % [
					Input.is_action_just_pressed("pantograph"), Input.is_action_pressed("pantograph"),
					InputMap.has_action("pantograph")])
			elif phase_frames == 2:
				print("PROBE DEBUG hold+1: just=%s pressed=%s" % [
					Input.is_action_just_pressed("pantograph"), Input.is_action_pressed("pantograph")])
			elif phase_frames == HOLD_FRAMES + 1:
				_input_action("pantograph", false)
			elif phase_frames > HOLD_FRAMES + 1:
				b_pressed = true
				pantograph_up_target = player.pantographUp
				print("PROBE DEBUG after release: just=%s pressed=%s pantographUp=%s pantograph=%s" % [
					Input.is_action_just_pressed("pantograph"), Input.is_action_pressed("pantograph"),
					player.pantographUp, player.pantograph])
				phase = Phase.WAIT_PANTO
				phase_frames = 0

		Phase.WAIT_PANTO:
			_dismiss_textbox()
			if player.pantograph:
				pantograph_rose = true
				phase = Phase.PRESS_E
				phase_frames = 0
			elif phase_frames > 420: ## 7s > pantographTime (5s)
				fail_reason = "pantograph never rose within 7s (pantographUp=%s, step=%s)" % [
					player.pantographUp, tutorial.step]
				phase = Phase.DONE

		Phase.PRESS_E:
			_dismiss_textbox()
			if phase_frames == 1:
				_input_action("engine", true)
			elif phase_frames == HOLD_FRAMES + 1:
				_input_action("engine", false)
			elif phase_frames > HOLD_FRAMES + 1:
				e_pressed = true
				phase = Phase.CHECK_ENGINE
				phase_frames = 0

		Phase.CHECK_ENGINE:
			_dismiss_textbox()
			if player.engine:
				engine_started = true
				phase = Phase.PRESS_O
				phase_frames = 0
			elif phase_frames > 30:
				fail_reason = "engine did not start after 'engine' press (pantograph=%s)" % player.pantograph
				phase = Phase.DONE

		Phase.PRESS_O:
			_dismiss_textbox()
			if phase_frames == 1:
				_input_action("doorClose", true)
			elif phase_frames == HOLD_FRAMES + 1:
				_input_action("doorClose", false)
			elif phase_frames > HOLD_FRAMES + 1:
				o_pressed = true
				phase = Phase.CHECK_DOORS
				phase_frames = 0

		Phase.CHECK_DOORS:
			_dismiss_textbox()
			if player.are_doors_closed():
				doors_closed = true
				phase = Phase.PRESS_I
				phase_frames = 0
			elif phase_frames > 360: ## 6s > door close animation (4s)
				fail_reason = "doors did not close within 6s (left_closed=%s right_closed=%s)" % [
					player.door_left.is_closed(), player.door_right.is_closed()]
				phase = Phase.DONE

		Phase.PRESS_I:
			_dismiss_textbox()
			if phase_frames == 1:
				_input_action("doorLeft", true)
			elif phase_frames == HOLD_FRAMES + 1:
				_input_action("doorLeft", false)
			elif phase_frames > HOLD_FRAMES + 1:
				i_pressed = true
				phase = Phase.CHECK_LEFT_DOOR
				phase_frames = 0

		Phase.CHECK_LEFT_DOOR:
			_dismiss_textbox()
			if player.door_left.is_opened():
				left_door_opened = true
				phase = Phase.DONE
			elif phase_frames > 360: ## 6s > door open animation (4s)
				fail_reason = "left door did not open within 6s (left_closed=%s left_opened=%s)" % [
					player.door_left.is_closed(), player.door_left.is_opened()]
				phase = Phase.DONE

		Phase.DONE:
			print("PROBE RESULT b=%s e=%s o=%s i=%s" % [b_pressed, e_pressed, o_pressed, i_pressed])
			print("PROBE RESULT pantographUp_after_B=%s pantograph_rose=%s" % [
				pantograph_up_target, pantograph_rose])
			print("PROBE RESULT engine_started=%s doors_closed=%s left_door_opened=%s" % [
				engine_started, doors_closed, left_door_opened])
			print("PROBE RESULT textboxes_dismissed=%d texts=%s" % [texts_seen.size(), texts_seen])
			print("PROBE RESULT final step=%s speed=%s" % [tutorial.step, player.speed])
			if fail_reason.is_empty():
				print("PROBE OK")
				quit(0)
			else:
				print("PROBE FAIL: " + fail_reason)
				phase = Phase.TAIL
				phase_frames = 0
				return false

		Phase.TAIL: ## Watch for the auto HINT_F2 textbox (8s of _process alive)
			_dismiss_textbox()
			if phase_frames in [60, 300, 540]: ## 1s, 5s, 9s
				print("PROBE TAIL t=%ds paused=%s processLongTimer=%s helpTimer=%s texts=%s" % [
					phase_frames / 60, paused, player.processLongTimer,
					player.check_for_player_helpTimer, texts_seen])
			if phase_frames > 600: ## 10s
				print("PROBE TAIL done: texts_seen=%s" % texts_seen)
				quit(1)
	return false


func _input_action(action: String, pressed: bool) -> void:
	if pressed:
		Input.action_press(action)
	else:
		Input.action_release(action)


## Ack any in-game message box: it pauses the whole tree until closed.
func _dismiss_textbox() -> void:
	if player == null:
		return
	if txtbox == null:
		txtbox = player.get_node_or_null("HUD/TextBox")
	if txtbox == null or not txtbox.visible:
		return
	var msg_node: Node = txtbox.get_node_or_null("MarginContainer/VBoxContainer/Message")
	if msg_node != null:
		var msg: String = msg_node.text
		if not texts_seen.has(msg):
			texts_seen.append(msg)
	txtbox._on_Ok_pressed()
