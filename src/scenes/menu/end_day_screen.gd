extends Control

@onready var correct_label: Label = $correct
@onready var wrong_label: Label = $wrong

func _ready() -> void:
	Util.mouse_visible()
	
	correct_label.text = "Correct Inspection: " + str(GameManager.correct_inspection)
	wrong_label.text = "Wrong Inspection: " + str(GameManager.wrong_inspection)

func _on_next_day_pressed() -> void:
	GameManager.current_day += 1
	SceneChanger.change_scene("main")
