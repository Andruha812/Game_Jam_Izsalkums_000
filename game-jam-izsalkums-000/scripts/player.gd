extends CharacterBody2D

#Variables
const SPEED = 100.0
@onready var _animated_sprite = $AnimatedSprite2D

#main movements function
func _physics_process(delta) -> void:

	var direction := Input.get_vector("MoveLeft", "MoveRight","MoveUp", "MoveDown")
	velocity = direction * SPEED
	

	move_and_slide()
	
# testing with animaitions
func _process(_delta):
	if Input.is_action_just_pressed("MoveDown"):
		_animated_sprite.play("default")
	else:
		_animated_sprite.stop()
