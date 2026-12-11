class_name Radio extends InteractableComponent

@onready var player: AudioStreamPlayer3D = $AudioStreamPlayer3D

var storylines: Array = []
var intermission: Array = []
var rstatic: AudioStreamMP3 = load(Registry.UID["radio_static"])

func _ready() -> void:
	player.stream = rstatic
	player.stream.set("loop_mode", 1)
	
	player.play()

func _on_interacted() -> void:
	player.stop()
	player.stream = null
