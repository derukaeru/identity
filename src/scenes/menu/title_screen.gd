extends Control

@onready var menu_sfx: AudioStreamPlayer = $menu_sfx
@onready var menu_hover: AudioStreamPlayer = $menu_hover
@onready var menu_buttons: Control = $menu_buttons

@onready var camera: Camera3D = $SubViewportContainer/SubViewport/Camera3D
@onready var inspection_booth: Node3D = $SubViewportContainer/SubViewport/inspection_booth

func _on_start_pressed() -> void:
	menu_sfx.play()
	camera_zoom()
	hide_mbuttons()
	SceneChanger.change_scene("main")

func _on_settings_pressed() -> void:
	menu_sfx.play()
	hide_mbuttons()

func _on_exit_pressed() -> void:
	menu_sfx.play()
	hide_mbuttons()

func button_hover() -> void:
	menu_hover.play()

func camera_zoom() -> void:
	var tween: Tween = get_tree().create_tween()
	
	camera.fov = 75.0
	tween.tween_property(camera, "fov", 55.0, 0.6)

func hide_mbuttons() -> void:
	menu_buttons.hide()

func _on_lamp_pressed() -> void:
	inspection_booth._on_desklamp_interacted()
