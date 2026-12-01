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

@onready var inspection_marker: Marker3D = $objects/inspection_location
var can_end_day: bool = false

var visitor_data_list: Array[VisitorData] = [
	preload("res://src/scripts/data/visitors/visitor1.tres"),
	preload("res://src/scripts/data/visitors/visitor2.tres"),
	preload("res://src/scripts/data/visitors/visitor3.tres"),
	preload("res://src/scripts/data/visitors/visitor4.tres"),
	preload("res://src/scripts/data/visitors/visitor5.tres"),
	preload("res://src/scripts/data/visitors/visitor6.tres"),
	preload("res://src/scripts/data/visitors/visitor7.tres"),
	preload("res://src/scripts/data/visitors/visitor8.tres"),
	preload("res://src/scripts/data/visitors/visitor9.tres"),
	preload("res://src/scripts/data/visitors/visitor10.tres"),
	preload("res://src/scripts/data/visitors/visitor11.tres"),
]

func _ready() -> void:
	EventManager.move_visitor.connect(move_visitor)
	EventManager.add_item.connect(add_item)
	
	EventManager.visitor_left.connect(visitor_left)
	EventManager.visitor_entered.connect(visitor_entered)
	
	can_end_day = false

func _process(delta: float) -> void:
	if GameManager.day_running:
		GameManager.time += delta
		
		if GameManager.time >= GameManager.max_time:
			GameManager.day_running = false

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
	if visitor_data_list.is_empty(): return
	
	var visitor: Visitor = load(Registry.UID["visitor"]).instantiate()
	
	var index: int = randi_range(0, visitor_data_list.size() - 1)
	var random_data: VisitorData = visitor_data_list.pop_at(index)
	
	visitor.data = random_data
	idle_path.add_child(visitor)

func add_item(item: Item) -> void:
	items.add_child(item)

func _on_deny_interacted() -> void:
	EventManager.deny_visitor.emit()
	deny_button_animation.play("click")

func _on_approve_interacted() -> void:
	EventManager.approve_visitor.emit()
	approve_button_animation.play("click")
	
func _on_lever_interacted() -> void:
	EventManager.inspect_visitor.emit(inspection_marker)

func visitor_left() -> void:
	if not GameManager.day_running: 
		EventManager.to_end_day.emit()
		can_end_day = true
		return
	spawn_visitor()

func visitor_entered() -> void:
	if not GameManager.day_running: 
		EventManager.to_end_day.emit()
		can_end_day = true
		return
	spawn_visitor()

func _on_door_interacted() -> void:
	if not can_end_day: return
	SceneChanger.change_scene("end_day_screen")

func _on_radio_interacted() -> void:
	if GameManager.day_running: return
	
	GameManager.day_running = true
	EventManager.start_day.emit()
	
	spawn_visitor()
