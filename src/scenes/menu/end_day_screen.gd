extends Control

func _ready() -> void:
	Util.mouse_visible()

func _on_next_day_pressed() -> void:
	GameManager.current_day += 1
	SceneChanger.change_scene("main")
