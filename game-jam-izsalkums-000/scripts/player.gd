extends CharacterBody2D

#Variables
const SPEED = 100.0
@export var MaxHP = 100.0
var current_hp: float
var invincible: bool = false 

#signals
signal hp_change_player(hp: float, max_hp: float)

#variablis with other nodes
@onready var _animated_sprite = $AnimatedSprite2D

#main movements function (moving on x and y axis)
func _physics_process(delta) -> void:
	var direction := Input.get_vector("MoveLeft", "MoveRight","MoveUp", "MoveDown")
	velocity = direction * SPEED
	
	move_and_slide()


func _ready() -> void:
	current_hp = MaxHP
	hp_change_player.emit(current_hp, MaxHP)

#MI risinajuns lai linkotu up ar hp bar
func _enter_tree() -> void:
	add_to_group("player")

func take_damage(amount: float):
	if invincible == true:
		return
	current_hp -= amount
	hp_change_player.emit(current_hp, MaxHP)

# testing with animaitions (doesnt work btw)
func _process(_delta):
	if Input.is_action_just_pressed("MoveDown"):
		_animated_sprite.play("default")
	else:
		_animated_sprite.stop()

#testing the hp bar (same as for the boss)
func _unhandled_input(_event: InputEvent) -> void:
	if Input.is_action_just_pressed("ui_accept"):
		take_damage(15)
		print(current_hp)
