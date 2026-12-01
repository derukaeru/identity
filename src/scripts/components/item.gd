class_name Item extends InteractableComponent

@export var item_name: String = ""

@export_category("Inspection")
@export var inspect_scale: float = 1.0
@export var inspect_rotation: Vector3 = Vector3.ZERO

func _ready() -> void:
	pass

func use() -> void:
	pass

func drop() -> void:
	show()
