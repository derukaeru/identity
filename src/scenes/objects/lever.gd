extends InteractableComponent

@onready var animation: AnimationPlayer = $bar_pivot/AnimationPlayer
@onready var sfx: AudioStreamPlayer3D = $AudioStreamPlayer3D

func interact() -> void:
	animation.play("toggle")
	await animation.animation_finished
	sfx.play()
	
	interacted.emit()
	animation.play_backwards("toggle")
	
