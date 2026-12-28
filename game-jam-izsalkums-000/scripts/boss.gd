extends CharacterBody2D

@export var speed: float = 70.0
@export var min_x: float = -110
@export var max_x: float = 110
var direction: bool = false #true pa labi #false pa kreisi
@onready var animation: AnimationPlayer = $AnimationPlayer

func _physics_process(_delta: float) -> void:
	velocity.y = 0
	if direction == true:
		velocity.x = speed
	else:
		velocity.x = -speed
	move_and_slide()
	if velocity.x != 0:
		if animation.current_animation!="Walk":
			animation.play("Walk")
	else:
		if animation.current_animation!="Idle":
			animation.play("Idle")
	if position.x <= min_x:
		position.x = min_x
		direction = true
	elif position.x >= max_x:
		position.x = max_x
		direction = false
