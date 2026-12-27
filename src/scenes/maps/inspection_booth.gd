extends Node3D

@onready var idle_path: Node3D = $idle_path
@onready var enter_path: Path3D = $enter_path
@onready var leave_path: Path3D = $leave_path
@onready var accept_path: Path3D = $accept_path

@onready var visitor_spawn: Node3D = $visitor_spawn
@onready var objects: Node3D = $objects
@onready var items: Node3D = $items

@onready var deny_button_animation: AnimationPlayer = $objects/deny/DenyButtonAnimation
@onready var approve_button_animation: AnimationPlayer = $objects/approve/ApproveButtonAnimation

@onready var desk_light: SpotLight3D = $objects/desklamp/SpotLight3D
@onready var desklight_sfx: AudioStreamPlayer3D = $objects/desklamp/AudioStreamPlayer3D

@onready var inspection_marker: Marker3D = $objects/inspection_location
var can_end_day: bool = false

var daily_visitors_limit: int = 7

func _ready() -> void:
	EventManager.move_visitor.connect(move_visitor)
	EventManager.add_item.connect(add_item)
	
	EventManager.visitor_left.connect(visitor_left)
	EventManager.visitor_entered.connect(visitor_entered)
	
	can_end_day = false
	GameManager.correct_inspection = 0
	GameManager.wrong_inspection = 0

func _process(_delta: float) -> void:
	if GameManager.day_running:
		if daily_visitors_limit <= 0:
			GameManager.day_running = false
		#GameManager.time += delta
		#
		#if GameManager.time >= GameManager.max_time:
			#GameManager.day_running = false

func move_visitor(visitor: Visitor) -> void:
	var state: Visitor.STATES = visitor.state
	
	match state:
		Visitor.STATES.WAITING:
			visitor.reparent(idle_path)
		Visitor.STATES.LEAVING:
			if visitor.accepted:
				visitor.reparent(accept_path)
			else:
				visitor.reparent(leave_path)
			visitor.progress_ratio = 0.0
		Visitor.STATES.ENTERING:
			visitor.reparent(enter_path)
			visitor.progress_ratio = 0.0

func spawn_visitor() -> void:
	if GameManager.visitor_data_list.is_empty() or daily_visitors_limit <= 0: return
	daily_visitors_limit -= 1
	
	var visitor: Visitor = load(Registry.UID["visitor"]).instantiate()
	var random_data: VisitorData 
	
	if GameManager.visitor_data_list.is_empty():
		random_data = VisitorData.new()
	else:
		random_data = GameManager.visitor_data_list.pop_at(0)
	
	visitor.data = random_data
	idle_path.add_child(visitor)

func add_item(item: Item) -> void:
	items.add_child(item)

func _on_deny_interacted() -> void:
	EventManager.deny_visitor.emit(false)
	deny_button_animation.play("click")

func _on_approve_interacted() -> void:
	EventManager.approve_visitor.emit(true)
	approve_button_animation.play("click")
	
func _on_lever_interacted() -> void:
	EventManager.inspect_visitor.emit(inspection_marker)

func visitor_left(infected: bool) -> void:
	visitor_moved()
	
	if infected:
		GameManager.correct_inspection += 1

func visitor_entered(infected: bool) -> void:
	visitor_moved()
	
	if infected:
		GameManager.wrong_inspection += 1

func visitor_moved() -> void:
	if not GameManager.day_running: 
		day_ends()
	else:
		spawn_visitor()

func day_ends() -> void:
	EventManager.to_end_day.emit()
	can_end_day = true

func _on_door_interacted() -> void:
	if not can_end_day: return
	SceneChanger.change_scene("end_day_screen")
	GameManager.day_end()

func _on_radio_interacted() -> void:
	if GameManager.day_running: return
	
	GameManager.day_running = true
	EventManager.start_day.emit()
	
	spawn_visitor()

func _on_desklamp_interacted() -> void:
	desk_light.visible = !desk_light.visible
	desklight_sfx.play()
