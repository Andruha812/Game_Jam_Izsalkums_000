extends CharacterBody2D

@export var speed: float = 80.0
@export var min_x: float = -150
@export var max_x: float = 150
var direction: bool = false #true pa labi #false pa kreisi
@onready var animation: AnimatedSprite2D = $AnimatedSprite2D

func _physics_process(_delta: float) -> void:
	velocity.y = 0
	if direction == true:
		velocity.x = speed
		animation.flip_h = false
	else:
		velocity.x = -speed
		animation.flip_h = true
	move_and_slide()
	if position.x <= min_x:
		position.x = min_x
		direction = true
	elif position.x >= max_x:
		position.x = max_x
		direction = false
