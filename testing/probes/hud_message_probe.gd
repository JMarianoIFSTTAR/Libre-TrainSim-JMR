extends SceneTree
## Headless probe for the HUD message path (F-TUT-02 collateral script error).
##
## The real run exposed a SCRIPT ERROR at HUD.gd:45: message_label.set_text(text,
## actions) was resolved to the native RichTextLabel.set_text (1 arg) because the
## GDScript override had a different arity. Fixed by renaming the override to
## set_text_with_actions(). This probe drives the exact spawn the versioned fiche
## uses (Tutorials/The Basics + JFR1_Red, EasyMode on), then calls the real
## HUD.send_message() path and asserts the label text was actually updated.
##
## Expected console markers (also asserted):
##   PROBE OK  - HUD message path works, no SCRIPT ERROR triggered by the call.

const THE_BASICS := "res://Worlds/Tutorials/scenarios/The Basics.tres"
const WORLD_SCENE := "res://Worlds/Tutorials/Tutorials.tscn"
const TRAIN := "res://Trains/JFR1/JFR1_Red.tscn"

enum Phase { INIT, WAIT_SPAWN, SEND, CHECK, DONE, TAIL }

var phase := Phase.INIT
var frames := 0
var phase_frames := 0
var root_autoload: Node
var world: Node
var player: Node
var hud: Node
var message_label: Node
var txtbox: Node
var sent := false
var label_after := ""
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
			if player != null and phase_frames > 30:
				hud = player.get_node_or_null("HUD")
				if hud == null:
					print("PROBE FAIL: player has no HUD node")
					quit(1)
					return false
				message_label = hud.get_node_or_null("PanelContainer/MessageLabel")
				phase = Phase.SEND
				phase_frames = 0

		Phase.SEND:
			_dismiss_textbox()
			if phase_frames == 1:
				print("PROBE INFO label_class=%s initial_text=%s" % [
					message_label.get_class(), message_label.text])
				## Real path used by check_station() / check_for_player_help():
				## send_message(text, actions) -> set_text_with_actions(text, actions).
				hud.send_message("Welcome to Tutorialhausen %s", ["pantograph"])
				sent = true
			elif phase_frames > 10:
				label_after = message_label.text
				print("PROBE INFO after_send_text=%s" % label_after)
				phase = Phase.CHECK
				phase_frames = 0

		Phase.CHECK:
			_dismiss_textbox()
			if not sent:
				fail_reason = "send_message was not called"
			elif label_after.is_empty() or label_after == "Welcome in Hainfurt":
				fail_reason = "label text was not updated by send_message (still %s)" % label_after
			elif not label_after.contains("Welcome to Tutorialhausen"):
				fail_reason = "label does not contain the sent message (got %s)" % label_after
			phase = Phase.DONE
			phase_frames = 0

		Phase.DONE:
			print("PROBE RESULT sent=%s label_after=%s" % [sent, label_after])
			if fail_reason.is_empty():
				print("PROBE OK")
				quit(0)
			else:
				print("PROBE FAIL: " + fail_reason)
				phase = Phase.TAIL
				phase_frames = 0
				return false

		Phase.TAIL:
			_dismiss_textbox()
			if phase_frames > 300: ## 5s of _process alive, let autoloads run
				quit(1)
	return false


## Ack any in-game message box: it pauses the whole tree until closed.
func _dismiss_textbox() -> void:
	if player == null:
		return
	if txtbox == null:
		txtbox = player.get_node_or_null("HUD/TextBox")
	if txtbox == null or not txtbox.visible:
		return
	txtbox._on_Ok_pressed()
