class_name Visitor extends PathFollow3D

enum STATES {
	IDLE,
	ENTERING,
	WAITING,
	LEAVING
}

@export var state: STATES = STATES.IDLE
@export var personality: VisitorData.Personalities = VisitorData.Personalities.NEUTRAL

@export var data: VisitorData = VisitorData.new()
@export var answers: Array[String] = []

var gave_id: bool = false
var accepted: bool = false

var items: Array[Item] = []
var searches: int = 3

@export var speed: float = 2.0

func _ready() -> void:
	EventManager.approve_visitor.connect(approved)
	EventManager.deny_visitor.connect(denied)
	EventManager.ask_question.connect(asked_question)

func _process(delta: float) -> void:
	match state:
		STATES.IDLE:
			state = STATES.ENTERING
			EventManager.move_visitor.emit(self)
		STATES.LEAVING:
			progress += speed * delta
			
			if has_arrived():
				if approved:
					EventManager.visitor_entered.emit()
				else:
					EventManager.visitor_left.emit()
				
				leave()
		STATES.ENTERING:
			progress += speed * delta
			
			if has_arrived():
				state = STATES.WAITING
				EventManager.visitor_waiting.emit()
				EventManager.move_visitor.emit(self)
		STATES.WAITING:
			give_id()

func approved() -> void:
	if state != STATES.WAITING: return
	state = STATES.LEAVING
	accepted = true
	EventManager.move_visitor.emit(self)

func denied() -> void:
	if state != STATES.WAITING: return
	state = STATES.LEAVING
	accepted = false
	EventManager.move_visitor.emit(self)

func _on_interactable_component_interacted() -> void:
	EventManager.dialogue.emit(data.dialogue)

func has_arrived() -> bool:
	if progress_ratio >= 1.0: return true
	return false

func give_id() -> void:
	if gave_id: return
	gave_id = true
	
	var id: Item = load(Registry.UID["id"]).instantiate()
	id.data = data
	
	items.append(id)
	
	EventManager.add_item.emit(id)
	id.global_position += Vector3(randf_range(-0.5, 0.5), 0, randf_range(-0.5, 0.5))

func give_item() -> void:
	pass

func asked_question(index: int) -> void:
	if index >= data.answers.size(): 
		EventManager.dialogue.emit("...")
	else: 
		var ans: Array = data.answers[index]
		EventManager.dialogue.emit(ans)

func leave() -> void:
	for c in items:
		c.queue_free()
	
	queue_free()
