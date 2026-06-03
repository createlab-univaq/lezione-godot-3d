class_name Player
extends CharacterBody3D

const SPEED = 5.0
const JUMP_VELOCITY = 4.5

@onready var camera_3d: Camera3D = $Camera3D
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var torch_timer: Timer = $TorchTimer
@onready var flashlight: Flashlight = $Grabbables/Flashlight

@export var MOUSE_SENSIBILITY: float = 0.003

var is_torch_out: bool = false
var torch_cooldown: bool = false

func _ready():
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		rotate_y(-event.relative.x * MOUSE_SENSIBILITY)
		camera_3d.rotate_x(-event.relative.y * MOUSE_SENSIBILITY)
		camera_3d.rotation.x = clamp(camera_3d.rotation.x, deg_to_rad(-60), deg_to_rad(70))

func _process(_delta):
	if Input.is_action_just_pressed("escape"):
		get_tree().quit()
	torch()

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var input_dir := Input.get_vector("left", "right", "up", "down")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)

	move_and_slide()

func torch():
	if torch_cooldown or not Input.is_action_just_pressed("torch"):
		return
	
	if not is_torch_out:
		animation_player.play("take_torch")
		animation_player.animation_finished.connect(turn_on_torch)
	else:
		flashlight.turn_off()
		animation_player.play_backwards("take_torch")
	
	torch_timer.start()
	torch_cooldown = true
	is_torch_out = not is_torch_out

func turn_on_torch(_anim_name: String):
	animation_player.animation_finished.disconnect(turn_on_torch)
	flashlight.turn_on()

func _on_torch_timer_timeout() -> void:
	torch_cooldown = false
