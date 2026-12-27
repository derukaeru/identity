extends CanvasLayer


@onready var pause_screen: Control = $pause_screen
@onready var tooltip: Label = $tooltip

@onready var dialogue_container: Control = $dialogue_container
@onready var dialogue: Label = $dialogue_container/dialogue_panel/dialogue

@onready var inspection_ui: Control = $inspection
@onready var object_pivot: Node3D = $inspection/SubViewportContainer/SubViewport/Node3D/ObjectPivot

@onready var questions_container: VBoxContainer = $dialogue_container/dialogue_panel/questions
@onready var continue_icon: TextureRect = $dialogue_container/dialogue_panel/continue

@onready var visitor_inspection: Control = $visitor_inspection
@onready var time_label: Label = $time
@onready var day_end: Label = $day_end
@onready var day_start: Label = $day_start

@onready var crosshair: ColorRect = $crosshair
@onready var parts_container: Control = $visitor_inspection/parts
@onready var description_panel: Panel = $visitor_inspection/description_panel
@onready var description_label: Label = $visitor_inspection/description_panel/description
@onready var click_sfx: AudioStreamPlayer = $click

@export var rotation_speed: float = 0.002
var dragging: bool = false

var is_typing: bool = false
var skip_typing: bool = false

var current_dialogue: Array = [""]
var current_dialog_index: int = 0
var type_speed: float = 0.02

var tooltip_hidden: bool = false

var questions: Array[String] = [
	"Where did you come from?",
	"What were you doing before all this?",
	"What is your purpose in the city?"
]

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	EventManager.show_tooltip.connect(show_tooltip)
	EventManager.hide_tooltip.connect(hide_tooltip)
	
	EventManager.hidden_tooltip.connect(func(): tooltip_hidden = true)
	EventManager.shown_tooltip.connect(func(): tooltip_hidden = false)
	
	EventManager.inspect_item.connect(open_inspection)
	EventManager.dialogue.connect(type_dialogue)
	
	EventManager.dialogue_finished.connect(_dialogue_finished)
	EventManager.to_end_day.connect(to_end_day)
	EventManager.start_day.connect(start_day)
	
	EventManager.part_info.connect(get_description)
	
	clear_dialogue()

func _process(_delta: float) -> void:
	if not GameManager.game_running: return
	
	if Input.is_action_just_pressed("ui_cancel"):
		if get_tree().paused:
			pause_screen.close()
			Util.mouse_captured()
			get_tree().paused = false
		else:
			get_tree().paused = true
			pause_screen.open()
			Util.mouse_visible()
	
	time_label.text = "time: " + str(int(GameManager.time)) + " / " + str(int(GameManager.max_time))

func show_tooltip(interactable: InteractableComponent) -> void:
	if tooltip_hidden: return
	tooltip.text = interactable.tooltip_text
	tooltip.show()
 
func hide_tooltip() -> void:
	tooltip.hide()

# dialogue

func type_letter(letter: String) -> void:
	dialogue.text += letter

func type_dialogue(dialog: Array) -> void:
	if is_typing: return
	clear_dialogue()
	
	current_dialogue = dialog
	show_dialogue()
	
	type_line(current_dialogue[current_dialog_index])
 
func type_line(line: String) -> void:
	if current_dialogue.size() <= current_dialog_index: 
		return EventManager.dialogue_finished.emit()
	
	dialogue.text = ""
	
	is_typing = true
	skip_typing = false
	
	for i in range(current_dialogue[current_dialog_index].length()):
		if skip_typing:
			break
		
		dialogue.text += line[i]
		await get_tree().create_timer(type_speed, false).timeout
	
	is_typing = false
	skip_typing = false
	
	EventManager.dialogue_finished.emit()

func clear_dialogue() -> void:
	dialogue.text = ""
	current_dialogue = []
	current_dialog_index = 0
	continue_icon.hide()
	questions_container.hide()
	
	is_typing = false
	skip_typing = false

func hide_dialogue() -> void:
	dialogue_container.hide()
	Util.mouse_captured()
	
	clear_dialogue()
	EventManager.close_dialogue.emit()

func show_dialogue() -> void:
	dialogue_container.show()
	Util.mouse_visible()
	continue_icon.hide()
	set_questions()
	EventManager.open_dialogue.emit()

func _dialogue_finished() -> void:
	if current_dialog_index >= current_dialogue.size() - 1:
		questions_container.show()
		
	continue_icon.show()

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			dragging = event.pressed
	
	if event is InputEventMouseMotion and dragging:
		object_pivot.rotate_y(event.relative.x * rotation_speed)
		object_pivot.rotate_x(event.relative.y * rotation_speed)
		
func open_inspection(item: Item = null) -> void:
	EventManager.stop_player_movement.emit()
	
	inspection_ui.show()
	Util.mouse_visible()
	
	object_pivot.rotation_degrees = item.inspect_rotation
	object_pivot.scale = Vector3.ONE
	
	for c in object_pivot.get_children():
		object_pivot.remove_child(c)
	
	var dupe_item: Item = item.duplicate()
	
	object_pivot.add_child(dupe_item)
	dupe_item.global_position = Vector3.ZERO
	dupe_item.transform = Transform3D()
	
	object_pivot.scale = object_pivot.scale * item.inspect_scale

func _on_exit_pressed() -> void:
	inspection_ui.hide()
	Util.mouse_captured()
	EventManager.continue_player_movement.emit()

func set_questions() -> void:
	var qboxes: Array[Node] = questions_container.get_children()
	for i in range(questions.size()):
		qboxes[i].text = questions[i]

func ask_question(index: int) -> void:
	if index >= questions.size(): return
	EventManager.ask_question.emit(index)
	questions_container.hide()

func dialogue_panel_clicked(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.is_pressed():
		if is_typing:
			skip_typing = true
			dialogue.text = current_dialogue[current_dialog_index]
		else:
			if current_dialog_index < current_dialogue.size() - 1:
				current_dialog_index += 1
				type_line(current_dialogue[current_dialog_index])
			else:
				hide_dialogue()

func open_visitor_inspection() -> void:
	visitor_inspection.show()
	visitor_inspection.grab_click_focus()

func hide_visitor_inspection() -> void:  
	visitor_inspection.hide()
	description_panel.hide()
	EventManager.inspect_visitor.emit()
	click_sfx.play()

func to_end_day() -> void:
	day_end.show()

func start_day() -> void:
	day_start.hide()

func hide_crosshair() -> void:
	crosshair.hide()

func show_crosshair() -> void:
	crosshair.show()

func set_parts() -> void:
	pass

func inspect_part(part_index: int) -> void:
	var part: SymptomData.BodyParts
	match part_index:
		0:
			part = SymptomData.BodyParts.eyes
		1:
			part = SymptomData.BodyParts.mouth
		2:
			part = SymptomData.BodyParts.neck
		3:
			part = SymptomData.BodyParts.arm
		4:
			part = SymptomData.BodyParts.chest
		5:
			part = SymptomData.BodyParts.stomach
	
	EventManager.inspect_part.emit(part)

func _on_parts_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.is_pressed():
			parts_container.hide()

func get_description(desc: String) -> void:
	description_label.text = desc
	description_panel.show()

func _on_description_panel_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.is_pressed() and event.button_index == MOUSE_BUTTON_LEFT:
			description_panel.hide()
			description_label.text = ""
