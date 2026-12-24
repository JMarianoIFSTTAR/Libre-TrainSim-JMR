extends SceneTree
## Headless probe for the SiFa scenario drive chain (fiche F-GST-02).
##
## Loads the German-Safety-Tutorials world with the "SiFa" scenario and
## JFR1_Red, exactly like the fiche launch flow, with EasyMode OFF (as the
## scenario expects: SifaModule requires it).
##
## Single input phases so a run covers the whole fiche:
##   * DRIVE   : hold only "acc+" (arrow up) like the fiche says. The train
##               must exceed 3 km/h and the tutorial must advance to step 1.
##   * ESCALATE: keep holding acc+ but do NOT touch SiFa: the SifaTimer (30 s)
##               must expire -> stage 1 (step 2), alarm -> stage 2 (step 3),
##               emergency brake -> stage 3 (step 4).
##   * REARM   : inject the "SiFa" action (Space). The module must re-arm
##               (stage back to 0, emergency brakes released) and the tutorial
##               must advance to step 5.
##
## If DRIVE fails, an extra RELEASE phase (hold acc+ & brake- to unwind
## brakeRoll) reports whether the old SEPARATE-control bug is present.
##
## Console markers:
##   PROBE INFO ...            - runtime state dumps (control/brake/command/...)
##   PROBE OK|PROBE FAIL ...   - verdict.

enum Phase {
	INIT,
	WAIT_TUT,
	REPORT0,
	DRIVE,
	ESCALATE,
	REARM,
	REPORT_RELEASE,
	RELEASE,
	REPORT1,
	FAILED,
	DONE,
}

const WORLD_SCENE := "res://Worlds/German-Safety-Tutorials/German-Safety-Tutorials.tscn"
const SCENARIO := "res://Worlds/German-Safety-Tutorials/scenarios/SiFa.tres"
const TRAIN := "res://Trains/JFR1/JFR1_Red.tscn"
const ROUTE := "Player" ## routes key in SiFa.tres
const START_TIME := 43200 ## 12:00, interval_start of the scenario
const DRIVE_FRAMES := 1200 ## 20 s of acc+ alone (fiche behaviour)
const ESCALATE_FRAMES := 5100 ## up to 85 s: 30 s timer + 2x 2.5 s warning + margin
const REARM_FRAMES := 600 ## up to 10 s for the Space re-arm to land
const RELEASE_FRAMES := 1200 ## 20 s of acc+ + brake-

var phase := Phase.INIT
var frames := 0
var phase_frames := 0
var root_autoload: Node
var world: Node
var player: Node
var tutorial: Node
var sifa: Node
var txtbox: Node

var texts_seen: Array[String] = []
var max_speed_kmh := 0.0
var saw_step_advance := false
var step_at_drive_end := -1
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
			root_autoload.current_scenario = SCENARIO
			root_autoload.selected_route = ROUTE
			root_autoload.selected_time = START_TIME
			root_autoload.selected_train = TRAIN
			root_autoload.Editor = false
			root_autoload.scenario_editor = false
			root_autoload.EasyMode = false ## fiche: Easy Mode OFF (Sifa needs it)
			var world_scene: PackedScene = load(WORLD_SCENE)
			if world_scene == null:
				print("PROBE FAIL: cannot load world scene")
				quit(1)
				return false
			world = world_scene.instantiate()
			root.add_child(world)
			phase = Phase.WAIT_TUT
			phase_frames = 0

		Phase.WAIT_TUT:
			_dismiss_textbox()
			player = world.get_node_or_null("Players/Player")
			tutorial = world.get_node_or_null("Scripting")
			if player != null and tutorial != null and tutorial.init_done and phase_frames > 60:
				sifa = player.get_node_or_null("SafetySystems/SifaModule")
				phase = Phase.REPORT0
				phase_frames = 0

		Phase.REPORT0:
			_dismiss_textbox()
			print("PROBE INFO t0 control_type=%s brakeRoll=%s accRoll=%s command=%s soll_command=%s technicalSoll=%s" % [
				player.control_type, player.brakeRoll, player.accRoll, player.command,
				player.soll_command, player.technicalSoll])
			print("PROBE INFO t0 engine=%s pantograph=%s pantographUp=%s enforced_braking=%s reverser=%s voltage=%s" % [
				player.engine, player.pantograph, player.pantographUp,
				player.enforced_braking, player.reverser, player.voltage])
			print("PROBE INFO t0 blockedAcceleration=%s doors_closed=%s speed_kmh=%s step=%s debug=%s" % [
				player.blockedAcceleration, player.are_doors_closed(),
				_kmh(player.speed), tutorial.step, player.debug])
			_dump_safety_systems("t0")
			phase = Phase.DRIVE
			phase_frames = 0

		Phase.DRIVE:
			_dismiss_textbox()
			## Hold only acc+ (arrow up): the one action the fiche asks for.
			if phase_frames == 1:
				Input.action_press("acc+")
			_watch("DRIVE")
			if phase_frames >= DRIVE_FRAMES:
				step_at_drive_end = tutorial.step
				if max_speed_kmh > 3.0 and tutorial.step >= 1:
					print("PROBE INFO DRIVE ok: speed_kmh=%s step=%d -> escalating" % [max_speed_kmh, tutorial.step])
					phase = Phase.ESCALATE
				else:
					## Probe of the (fixed) failure path: does unwinding brakeRoll help?
					phase = Phase.REPORT_RELEASE
				phase_frames = 0

		Phase.ESCALATE:
			_dismiss_textbox()
			## Keep driving, never touch SiFa: wait for the escalation chain.
			_watch("ESCALATE")
			if tutorial.step >= 4:
				print("PROBE INFO ESCALATE ok: emergency brake reached (step=%d stage=%d)" % [tutorial.step, sifa.stage])
				phase = Phase.REARM
				phase_frames = 0
			elif phase_frames >= ESCALATE_FRAMES:
				print("PROBE FAIL: escalation timeout at step=%d stage=%d speed_kmh=%s timer_stopped=%s" % [
					tutorial.step, sifa.stage, _kmh(player.speed),
					sifa.get_node("SifaTimer").is_stopped()])
				phase = Phase.FAILED
				phase_frames = 0

		Phase.REARM:
			_dismiss_textbox()
			if phase_frames == 1:
				## Inject a real SiFa key press (Space). Only SifaModule listens
				## to this action; the tutorial re-enables it at step 4.
				var ev_press := InputEventAction.new()
				ev_press.action = "SiFa"
				ev_press.pressed = true
				Input.parse_input_event(ev_press)
				print("PROBE INFO REARM injected SiFa press")
			if phase_frames == 30:
				var ev_release := InputEventAction.new()
				ev_release.action = "SiFa"
				ev_release.pressed = false
				Input.parse_input_event(ev_release)
				print("PROBE INFO REARM injected SiFa release (stage=%d step=%d)" % [sifa.stage, tutorial.step])
			_watch("REARM")
			if sifa.stage == 0 and tutorial.step >= 5:
				print("PROBE INFO REARM ok: stage=0 step=%d enforced_braking=%s" % [tutorial.step, player.enforced_braking])
				phase = Phase.REPORT1
				phase_frames = 0
			elif phase_frames >= REARM_FRAMES:
				print("PROBE FAIL: re-arm timeout (stage=%d step=%d enforced_braking=%s)" % [
					sifa.stage, tutorial.step, player.enforced_braking])
				phase = Phase.FAILED
				phase_frames = 0

		Phase.REPORT_RELEASE:
			_dismiss_textbox()
			print("PROBE INFO release_pre brakeRoll=%s accRoll=%s command=%s soll=%s technicalSoll=%s enforced=%s blockAcc=%s speed_kmh=%s stage=%s" % [
				player.brakeRoll, player.accRoll, player.command, player.soll_command,
				player.technicalSoll, player.enforced_braking, player.blockedAcceleration,
				_kmh(player.speed), sifa.stage])
			phase = Phase.RELEASE
			phase_frames = 0

		Phase.RELEASE:
			_dismiss_textbox()
			## Unwind the brake: hold acc+ and hold brake- (arrow left).
			if phase_frames == 1:
				Input.action_press("acc+")
				Input.action_press("brake-")
			_watch("RELEASE")
			if phase_frames >= RELEASE_FRAMES:
				Input.action_release("acc+")
				Input.action_release("brake-")
				phase = Phase.REPORT1
				phase_frames = 0

		Phase.REPORT1:
			_dismiss_textbox()
			Input.action_release("acc+")
			Input.action_release("brake-")
			print("PROBE INFO final control_type=%s brakeRoll=%s accRoll=%s command=%s soll=%s technicalSoll=%s" % [
				player.control_type, player.brakeRoll, player.accRoll, player.command,
				player.soll_command, player.technicalSoll])
			print("PROBE INFO final blockedAcc=%s enforced_braking=%s engine=%s pantograph=%s pantographUp=%s voltage=%s" % [
				player.blockedAcceleration, player.enforced_braking, player.engine,
				player.pantograph, player.pantographUp, player.voltage])
			print("PROBE INFO final speed_kmh=%s max_speed_kmh=%s step=%s sifa_stage=%s" % [
				_kmh(player.speed), max_speed_kmh, tutorial.step, sifa.stage])
			_dump_safety_systems("final")
			print("PROBE INFO textboxes=%s" % str(texts_seen))
			if tutorial.step >= 5 and sifa.stage == 0:
				print("PROBE OK")
				quit(0)
			elif step_at_drive_end < 1 and max_speed_kmh > 3.0 and tutorial.step >= 1:
				print("PROBE FAIL: train moves only after unwinding brakeRoll (SEPARATE control + brakeRoll=-1 default blocks the fiche's 'up' input; cause: control_type mismatch)")
				phase = Phase.FAILED
				phase_frames = 0
			else:
				print("PROBE FAIL: %s" % fail_reason)
				phase = Phase.FAILED
				phase_frames = 0

		Phase.FAILED:
			quit(1)
			return false

		Phase.DONE:
			quit(1)
			return false
	return false


func _watch(tag: String) -> void:
	var kmh: float = _kmh(player.speed)
	if kmh > max_speed_kmh:
		max_speed_kmh = kmh
	if tutorial.step > 0 and not saw_step_advance:
		saw_step_advance = true
		print("PROBE INFO %s first step advance to %d at frame %d (speed_kmh=%s)" % [
			tag, tutorial.step, frames, kmh])
	if phase_frames % 300 == 0: ## every 5 s
		print("PROBE %s t=%ds control=%s brakeRoll=%s accRoll=%s command=%s soll=%s tech=%s enforced=%s engine=%s blockAcc=%s speed_kmh=%s step=%s stage=%s" % [
			tag, phase_frames / 60, player.control_type, player.brakeRoll, player.accRoll,
			player.command, player.soll_command, player.technicalSoll,
			player.enforced_braking, player.engine, player.blockedAcceleration,
			kmh, tutorial.step, sifa.stage])


func _dump_safety_systems(tag: String) -> void:
	if player == null:
		return
	var sys_node: Node = player.get_node_or_null("SafetySystems")
	if sys_node == null:
		print("PROBE INFO %s SafetySystems <none>" % tag)
		return
	for sys in sys_node.get_children():
		var extra := ""
		if sys.has_method("is_sifa_enabled") or sys.name.find("Sifa") >= 0:
			var timer: Node = sys.get_node_or_null("SifaTimer")
			extra = " stage=%s timer_stopped=%s" % [sys.stage, timer.is_stopped() if timer != null else "?"]
		elif sys.name.find("PZB") >= 0:
			extra = " pzb_mode=%s" % sys.pzb_mode
		print("PROBE INFO %s SafetySystem %s requires_emergency_braking=%s%s" % [
			tag, sys.name, sys.requires_emergency_braking, extra])


## Autoload singletons (Math) are not resolvable in --script standalone
## scripts, so convert manually: 1 m/s == 3.6 km/h.
func _kmh(speed_mps: float) -> float:
	return speed_mps * 3.6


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
