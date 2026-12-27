class_name Visitor extends PathFollow3D

@onready var skeleton: Skeleton3D = $Skeleton3D
@onready var animation: AnimationPlayer = $AnimationPlayer

enum STATES {
	IDLE,
	ENTERING,
	WAITING,
	LEAVING 
}

@export var state: STATES = STATES.IDLE
@export var personality: VisitorData.Personalities = VisitorData.Personalities.NEUTRAL

@export var data: VisitorData = VisitorData.new()

var gave_id: bool = false
var accepted: bool = false

var items: Array[Item] = []
var searches: int = 3

@export var speed: float = 2.0

func _ready() -> void:
	EventManager.approve_visitor.connect(processed)
	EventManager.deny_visitor.connect(processed)
	EventManager.ask_question.connect(asked_question)
	
	EventManager.inspect_part.connect(inspect_part)
	
	var model: MeshInstance3D = load(Registry.MODELS[data.model_id]).instantiate()
	skeleton.add_child(model)

func _process(delta: float) -> void:
	match state:
		STATES.IDLE:
			state = STATES.ENTERING
			animation.play("walking_man")
			EventManager.move_visitor.emit(self)
		STATES.LEAVING:
			progress += speed * delta
			
			if has_arrived():
				if accepted:
					EventManager.visitor_entered.emit(data.infected)
				else:
					EventManager.visitor_left.emit(data.infected)
				
				leave()
		STATES.ENTERING:
			progress += speed * delta
			
			if has_arrived():
				state = STATES.WAITING
				EventManager.visitor_waiting.emit()
				EventManager.move_visitor.emit(self)
				turn_left()
		STATES.WAITING:
			give_id()

func processed(_accepted: bool) -> void:
	if state != STATES.WAITING: return
	state = STATES.LEAVING
	accepted = _accepted
	EventManager.move_visitor.emit(self)
	animation.play("walking_man")
	
	for c in items:
		c.queue_free()

func _on_interactable_component_interacted() -> void:
	EventManager.dialogue.emit(data.dialogue)

func has_arrived() -> bool:
	if progress_ratio >= 1.0: return true
	return false

func give_id() -> void:
	if gave_id: return
	gave_id = true
	animation.play("idle_man")
	
	var id: Item = load(Registry.UID["id"]).instantiate()
	id.data = data
	
	items.append(id)
	
	EventManager.add_item.emit(id)
	id.global_position += Vector3(randf_range(-0.4, 0.4), 0, randf_range(-0.4, 0.4))

func give_item() -> void:
	pass

func asked_question(index: int) -> void:
	if index >= data.answers.size(): 
		EventManager.dialogue.emit("...")
	else: 
		var ans: Array = data.answers[index]
		EventManager.dialogue.emit(ans)

func leave() -> void:
	queue_free()

# WARNING: At the crossroads, don't run this function
func turn_left() -> void:
	var tween = create_tween()
	tween.tween_property(self, "rotation:y", rotation.y + deg_to_rad(90), 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

func inspect_part(part: SymptomData.BodyParts) -> void:
	for symptom: SymptomData in data.symptoms:
		if symptom.body_part == part:
			EventManager.part_info.emit(symptom.description)
			return
	EventManager.part_info.emit("Nothing unusual.")
