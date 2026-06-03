class_name Flashlight
extends Node3D

@onready var spot_light_3d: SpotLight3D = $SpotLight3D

func _ready() -> void:
	turn_off()

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("use_item"):
		power()

func turn_on():
	spot_light_3d.visible = true

func turn_off():
	spot_light_3d.visible = false

func power():
	spot_light_3d.visible = not spot_light_3d.visible
