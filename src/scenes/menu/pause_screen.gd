extends Control

@onready var menu_sfx: AudioStreamPlayer = $menu_hover
@onready var menu_hover: AudioStreamPlayer = $menu_hover

func _on_resume_pressed() -> void:
	get_tree().paused = false
	Util.mouse_captured()
	hide()
	menu_sfx.play()

func _on_settings_pressed() -> void:
	menu_sfx.play()

func _on_exit_pressed() -> void:
	SceneChanger.change_scene("title_screen")
	menu_sfx.play()
	
func open() -> void:
	show()

func close() -> void:
	hide()

func hover() -> void:
	menu_hover.play()
