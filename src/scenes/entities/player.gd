class_name Player extends CharacterBody3D

@onready var camera_anchor: Node3D = $CameraAnchor
@onready var camera: Camera3D = $CameraAnchor/Camera3D
@onready var raycast: RayCast3D = $CameraAnchor/Camera3D/RayCast3D
@onready var ui: CanvasLayer = $ui

@onready var cam_sfx: AudioStreamPlayer = $CameraAnchor/AudioStreamPlayer

var camera_tween: Tween

var bob_time: float = 0.0
var bob_frequency: float = 6.0
var bob_h: float = 0.1
var bob_v: float = 0.2

const TILT_STRAFE_AMOUNT: float = 1.4
const TILT_LOOK_AMOUNT: float = 1.5
const TILT_RETURN_SPEED: float = 6.0
var tilt_target: float = 0.0
var mouse_sensitivity: float = 0.001
var default_speed: float = 3.4
var speed: float = default_speed

@export var gravity: float = 9.8

var current_interactable: InteractableComponent = null
var item_held: Item = null

var in_dialogue: bool = false
var can_move: bool = true
var inspecting: bool = false
var can_look: bool = true

var default_cam_transform: Transform3D
var inspection_position: Marker3D

func _ready() -> void:
	Util.mouse_captured()
	
	EventManager.stop_player_movement.connect(stop_movement)
	EventManager.continue_player_movement.connect(continue_movement)

	EventManager.open_dialogue.connect(open_dialogue)
	EventManager.close_dialogue.connect(close_dialogue)
	
	EventManager.inspect_visitor.connect(toggle_inspection)
	default_cam_transform = camera.global_transform

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta

	var input = Vector2(Input.get_axis("left", "right"), Input.get_axis("forward", "backward"))
	
	if can_move:
		var direction = (camera.global_transform.basis * Vector3(input.x, 0, input.y)).normalized()
		direction.y = 0
		
		if direction.length() > 0.1:
			direction = direction.normalized()
			camera_bob(delta)
		else:
			camera_reset(delta)
		velocity = direction * speed
	
	move_and_slide()
	camera_tilt(delta, input)

func _process(_delta: float) -> void:
	var new_interactable: InteractableComponent = null
	
	if raycast.is_colliding():
		var collider = raycast.get_collider()
		if collider is InteractableComponent:
			new_interactable = collider
	
	if new_interactable != current_interactable:
		current_interactable = new_interactable
		if current_interactable:
			EventManager.show_tooltip.emit(current_interactable)
		else:
			EventManager.hide_tooltip.emit()

func camera_tilt(delta: float, input: Vector2) -> void:
	tilt_target += -input.x * TILT_STRAFE_AMOUNT * delta * 10
	
	tilt_target = clamp(tilt_target, -TILT_STRAFE_AMOUNT - TILT_LOOK_AMOUNT, TILT_STRAFE_AMOUNT + TILT_LOOK_AMOUNT)
	tilt_target = lerp(tilt_target, 0.0, TILT_RETURN_SPEED * delta)
	
	camera.rotation_degrees.z = tilt_target

func camera_bob(delta: float) -> void:
	bob_time += delta * bob_frequency
	
	var target_h = sin(bob_time) * bob_v
	var target_v = abs(sin(bob_time)) * bob_h
	
	camera.h_offset = lerp(camera.h_offset, target_h, 5.0 * delta)
	camera.v_offset = lerp(camera.v_offset, target_v, 5.0 * delta)

func camera_reset(delta: float) -> void:
	camera.h_offset = lerp(camera.h_offset, 0.0, 8.0 * delta)
	camera.v_offset = lerp(camera.v_offset, 0.0, 8.0 * delta)

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_RIGHT and event.is_pressed():
			_interact()

func _unhandled_input(event: InputEvent) -> void:
	if not can_look or inspecting: return
	
	if event is InputEventMouseMotion:
		camera.global_rotation.x -= event.relative.y * mouse_sensitivity
		camera.global_rotation.x = clamp(camera.global_rotation.x, -1.3, 1)
		camera.global_rotation.y -= event.relative.x * mouse_sensitivity
		
		tilt_target += -event.relative.x * mouse_sensitivity * TILT_LOOK_AMOUNT

func _interact() -> void:
	if in_dialogue or inspecting: return
	
	var collider := raycast.get_collider()
	if collider is Item:
		EventManager.inspect_item.emit(collider)
	elif collider is InteractableComponent:
		collider.interact()
		return
	else:
		if item_held:
			item_held.use()

func stop_movement() -> void:
	can_move = false
	velocity = Vector3.ZERO

func continue_movement() -> void:
	can_move = true

func close_dialogue() -> void:
	in_dialogue = false
	can_look = true
	continue_movement()
	EventManager.shown_tooltip.emit()

func open_dialogue() -> void:
	in_dialogue = true
	can_look = false
	stop_movement()
	EventManager.hidden_tooltip.emit()

func toggle_inspection(marker: Marker3D = null) -> void:
	if not GameManager.has_visitor: return
	
	if camera_tween and camera_tween.is_running():
		camera_tween.kill()
	
	if marker:
		inspection_position = marker
	inspecting = !inspecting
	
	var target_transform: Transform3D
	if inspecting:
		target_transform = inspection_position.global_transform
		can_look = false
		stop_movement()
		cam_sfx.play()
		ui.hide_crosshair()
		ui.visitor_inspection.show()
		Util.mouse_visible()
		EventManager.hidden_tooltip.emit()
	else:
		target_transform = camera_anchor.global_transform
		can_look = true
		continue_movement()
		
		ui.show_crosshair()
		ui.visitor_inspection.hide()
		Util.mouse_captured()
		EventManager.shown_tooltip.emit()
	
	camera_tween = create_tween()
	camera_tween.set_trans(Tween.TRANS_SINE)
	camera_tween.set_ease(Tween.EASE_IN_OUT)
	camera_tween.tween_property(camera, "global_transform", target_transform, 0.4)
	
