extends Control

var save_path := "user://config.cfg"

@onready var create_menu: BoxContainer = $CreateMenu


func _ready():
	# Update GUI language directly at launch
	jSettings.update_and_prepare_language_handling()

	$Version.text = "Version: %s" % ProjectSettings["application/version/label"]
	if ProjectSettings["application/version/broken"]:
		$Version.add_color_override("font_color", Color.WEB_MAROON)
	elif ProjectSettings["application/version/dirty"]:
		$Version.add_color_override("font_color", Color.YELLOW)
	var openTimes = jSaveManager.get_value("open_times", 0)
	openTimes += 1
	jSaveManager.save_value("open_times", openTimes)
	var feedbackPressed = jSaveManager.get_value("feedback_pressed", false)
	if openTimes > 3 and not feedbackPressed and not Root.mobile_version:
		$Feedback/VBoxContainer/RichTextLabel.text = tr("MENU_FEEDBACK_QUESTION")
		$Feedback.popup()
		$Feedback/VBoxContainer/HBoxContainer/OpenWebBrowser.grab_focus()
	else:
		$Buttons/Play.grab_focus()

	updateBottmLabels()
	Log.info("Using version: %s" % ProjectSettings["application/version/label"])
	Log.verbose("Main menu loaded")


	# Signal connections for UI focus

	Validate.ok(create_menu.connect("visibility_changed", Callable(self, "_on_CreateMenu_visibility_changed")))

	Validate.ok($Feedback.connect("popup_hide", Callable($Buttons/Play, "grab_focus")))

	Validate.ok($Play.connect("visibility_changed", Callable(self, "_on_panel_visibility_changed").bind($Play, $Buttons/Play)))
	Validate.ok($Content.connect("visibility_changed", Callable(self, "_on_panel_visibility_changed").bind($Content, $Buttons/Content)))
	Validate.ok(jSettings.get_node("JSettings").connect("visibility_changed", Callable(self, "_on_panel_visibility_changed").bind(jSettings.get_node("JSettings"), $Buttons/Settings)))
	Validate.ok($About.connect("visibility_changed", Callable(self, "_on_panel_visibility_changed").bind($About, $Buttons/About)))

	Validate.ok($TrackEditorSelection.connect("visibility_changed", Callable(self, "_on_panel_visibility_changed").bind($TrackEditorSelection, $CreateMenu/TrackEditor)))
	Validate.ok($ScenarioEditorSelection.connect("visibility_changed", Callable(self, "_on_panel_visibility_changed").bind($ScenarioEditorSelection, $CreateMenu/ScenarioEditor)))


func _unhandled_input(event: InputEvent) -> void:
	if create_menu.visible and event.is_action_pressed("ui_cancel"):
		_on_CreateMenu_Back_pressed()
		accept_event()


func _on_Quit_pressed():
	get_tree().quit()


func updateBottmLabels():
	$LabelMusic.visible = jSaveManager.get_setting("musicVolume", 0.0) != 0.0
	$Version.visible = !OS.has_feature("mobile")


func _on_PlayFront_pressed():
	$Play.show()


func _on_Content_pressed():
	$Content.show()


func _on_SettingsFront_pressed():
	jSettings.popup()


func _on_AboutFront_pressed():
	$About.show()


func _on_ButtonFeedback_pressed():
	jSaveManager.save_value("feedback_pressed", true)
	var _unused = OS.shell_open("https://www.libretrainsim.org/feedback")


func _on_OpenWebBrowser_pressed():
	_on_ButtonFeedback_pressed()
	$Feedback.hide()


func _on_Later_pressed():
	$Feedback.hide()


func _on_FrontCreate_pressed():
	$Buttons.hide()
	create_menu.show()


func _on_TrackEditor_pressed():
	$TrackEditorSelection.show()


func _on_CreateMenu_Back_pressed():
	create_menu.hide()
	$Buttons.show()


func _on_CreateMenu_visibility_changed() -> void:
	if create_menu.visible:
		$CreateMenu/Back.grab_focus()
	else:
		$Buttons/Create.grab_focus()


func _on_panel_visibility_changed(panel: CanvasItem, focus_target: Control) -> void:
	if not panel.visible:
		focus_target.grab_focus()


func _on_ScenarioEditor_pressed():
	$ScenarioEditorSelection.show()
