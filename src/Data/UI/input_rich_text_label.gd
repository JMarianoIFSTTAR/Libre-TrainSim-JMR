class_name InputRichTextLabel
extends RichTextLabel


@export var actions := []
@export var centered := false


@onready var translation_id := text


func _ready() -> void:
	bbcode_enabled = true
	update_text()
	ControllerIcons.connect("input_type_changed", Callable(self, "update_text"))


func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED:
		update_text()


@warning_ignore("native_method_override")
func set_text(text: String, p_actions := []) -> void:
	translation_id = text
	actions = p_actions
	update_text()


func update_text(_x = null) -> void:
	# NOTIFICATION_TRANSLATION_CHANGED can fire while the node is still being
	# added to the tree, before the @onready members are initialized. At that
	# point translation_id is still "" and tr("") returns an empty string, which
	# would overwrite the raw text (the translation key) before it is captured.
	if translation_id.is_empty():
		return
	var font := get_theme_font("normal_font")
	var icon_size := font.get_height() + font.get_descent()
	var replaces := []
	for possible_action in actions:
		var combinations := ""
		for action in ControllerIcons.get_action_paths(possible_action):
			combinations += "[font=res://Data/Fonts/image_offset_pseudo_%s.tres][img=%d]%s[/img][/font]" % [get_font_specifier(), icon_size, action]
		replaces.push_back(combinations)
	# Godot 4's String `%` is strict and raises a runtime error on any
	# placeholder/argument mismatch, whereas Godot 3 silently ignored it.
	# Only substitute the action icons when the text has exactly one
	# placeholder per action; otherwise keep the raw (possibly untranslated)
	# text. This tolerates missing translations without breaking the HUD.
	var base_text: String = tr(translation_id)
	if not replaces.is_empty() and base_text.count("%s") == replaces.size():
		base_text = base_text % replaces
	if centered:
		text = "[center]%s[/center]" % base_text
		return
	text = base_text

func get_font_specifier() -> String:
	var font = get_theme_font("normal_font").resource_path.get_file()
	if font == "FontMedium.tres":
		return "medium"
	return "ingame"
