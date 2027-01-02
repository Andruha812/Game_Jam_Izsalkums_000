extends CharacterBody2D

#Variables
const DASH_SPEED = 250.0
const DASH_TIME = 0.15
const DASH_COOLDOWN = 1
var SPEED = 100.0
@export var MaxHP = 100.0
var current_hp: float
var invincible: bool = false 
var dash_direction = Vector2.ZERO
var dash_time_left := 0.0
var dash_cooldown_left := 0.0

#signals
signal hp_change_player(hp: float, max_hp: float)
signal ammo_changed(new_ammount: int)
signal player_hit()

#variablis with other nodes

const player_projectile = preload("res://scene/player_projectile.tscn")
var projectile_count: int = 0
var is_dead: bool = false
@onready var animation_player: AnimationPlayer = $AnimationPlayer

func add_projectiles(amount: int):
	projectile_count += amount
	ammo_changed.emit(projectile_count)
	
#main movements function (moving on x and y axis)
func _physics_process(delta) -> void:
	if is_dead == true:
		return
	
	var direction := Input.get_vector("MoveLeft", "MoveRight","MoveUp", "MoveDown")
	velocity = direction * SPEED
	if dash_time_left <= 0:
		if direction.x < 0:
			animation_player.play("walk_left")
		elif direction.x > 0:
			animation_player.play("walk_right")
		elif direction.y < 0:
			animation_player.play("walk_up")
		elif direction.y > 0:
			animation_player.play("walk_down")
		elif direction == Vector2.ZERO:
			animation_player.play("idle")
	
	if Input.is_action_just_pressed("Projectile Attack"):
		projectileShot()
	
	
	dash_cooldown_left -= delta

	# did use ai for this part
	if Input.is_action_just_pressed("I-frame dodge") and dash_cooldown_left <= 0 and direction != Vector2.ZERO:
		dash_direction = direction.normalized()
		dash_time_left = DASH_TIME
		dash_cooldown_left = DASH_COOLDOWN
		invincible = true
		animation_player.play("dash")

	if dash_time_left > 0:
		dash_time_left -= delta
		velocity = dash_direction * DASH_SPEED
		if dash_time_left <= 0:
			invincible = false
	else:
		velocity = direction * SPEED
	
	move_and_slide()


func _ready() -> void:
	current_hp = MaxHP
	hp_change_player.emit(current_hp, MaxHP)
	ammo_changed.emit(projectile_count)

#MI risinajuns lai linkotu up ar hp bar
func _enter_tree() -> void:
	add_to_group("player")

func take_damage(amount: float):
	if invincible == true or is_dead == true:
		return
	player_hit.emit()
	current_hp -= amount
	if current_hp <= 0:
		current_hp = 0
		is_dead = true
		hp_change_player.emit(current_hp, MaxHP)
		animation_player.play("death")
		return
	hp_change_player.emit(current_hp, MaxHP)

# Projectile function tutorial video helped so figure it out as you go?
func projectileShot():
	if projectile_count <= 0 or is_dead == true:
		return
	else:
		projectile_count -= 1
		ammo_changed.emit(projectile_count)
		var player_projectile_instance = player_projectile.instantiate()
		get_tree().current_scene.add_child(player_projectile_instance)
		var dir = (get_global_mouse_position() - global_position).normalized()
		player_projectile_instance.global_position = global_position
		player_projectile_instance.rotation = dir.angle()
		player_projectile_instance.velocity = dir * 200

#testing the hp bar (same as for the boss)
func _unhandled_input(_event: InputEvent) -> void:
	pass
