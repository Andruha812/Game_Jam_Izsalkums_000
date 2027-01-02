extends CharacterBody2D

signal hp_change(hp: float, max_hp: float)
signal phase_change(new_phase: Phase)
signal dead

@export var speed: float = 70.0
@export var speed2: float = 95.0
@export var speed3: float = 120.0
@export var min_x: float = -110
@export var max_x: float = 110
@export var max_hp: float = 300
@export var projectile: PackedScene
@export var big_projectile: PackedScene
@export var laser_drone: PackedScene
@export var projectile_pickup: PackedScene
var direction: bool = false #true pa labi #false pa kreisi
var current_hp: float
var invincible: bool = false 
var base_color = Color.WHITE
var wave_active: bool = false
var wave_spawning_done: bool = false
var player_hit_in_wave: bool = false 
@onready var animation: AnimationPlayer = $AnimationPlayer
@onready var sprites: Node2D = $Sprites
@onready var body_node: Sprite2D = sprites.get_node("Body")
@onready var hat_node: Sprite2D = body_node.get_node("Hat")
@onready var attacktimer: Timer = $Attacktimer
@onready var collision_shape_2d: CollisionShape2D = $CollisionShape2D

enum Phase{PHASE_1, PHASE_2, PHASE_3}
enum Status{MOVE, PHASE_CHANGE, DEAD, TELEGRAPH, ATTACK}
var current_phase: Phase = Phase.PHASE_1
var current_status: Status = Status.MOVE

func die():
	collision_shape_2d.set_deferred("disabled", true)
	await get_tree().create_timer(1.0).timeout
	var tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property(sprites, "modulate", Color.TRANSPARENT, 1)
	tween.tween_property(sprites, "scale", Vector2.ZERO, 1)
	await  tween.finished
	queue_free()

func drop_hat() -> void:
	var start_pos: Vector2 = hat_node.global_position
	var parent_node := hat_node.get_parent()
	if parent_node != null:
		parent_node.remove_child(hat_node)
	get_tree().current_scene.add_child(hat_node)
	hat_node.global_position = start_pos
	hat_node.scale = Vector2(0.15, 0.15)
	
	var tween := create_tween()
	tween.tween_property(hat_node, "global_position:y", start_pos.y + 30, 0.45)
	tween.tween_property(hat_node, "modulate", Color.TRANSPARENT, 5)

func change_phase(new_phase: Phase):
	current_phase = new_phase
	phase_change.emit(current_phase)
	invincible = true
	current_status = Status.PHASE_CHANGE
	sprites.modulate = base_color
	animation.play("phase_switch")
	body_node.frame += 1
	hat_node.frame += 1
	if new_phase == Phase.PHASE_2:
		attacktimer.wait_time = 1.6
	elif new_phase == Phase.PHASE_3:
		attacktimer.wait_time = 2.3
		hat_node.z_index =  body_node.z_index - 1
		drop_hat()
	await get_tree().create_timer(1.0).timeout
	if current_status == Status.DEAD:
		return
	invincible = false
	sprites.modulate = base_color
	current_status = Status.MOVE

func take_damage(amount: float):
	if current_status == Status.DEAD or invincible == true:
		return
	current_hp -= amount
	if (current_hp <= 0):
		wave_active = false
		current_hp=0
		current_status = Status.DEAD
		attacktimer.stop()
		hp_change.emit(current_hp, max_hp)
		dead.emit()
		die()
		return
	else:
		var hp_ratio = current_hp / max_hp
		if hp_ratio <= 0.33 && current_phase != Phase.PHASE_3:
			change_phase(Phase.PHASE_3)
		elif hp_ratio <= 0.66 && current_phase == Phase.PHASE_1:
			change_phase(Phase.PHASE_2)
	hp_change.emit(current_hp, max_hp)
	if current_status == Status.MOVE:
		sprites.modulate = Color.RED
		await get_tree().create_timer(0.1).timeout
		if current_status == Status.MOVE:
			sprites.modulate = base_color
	
func _on_player_hit():
	if wave_active == true:
		player_hit_in_wave = true

func _ready() -> void:
	current_hp = max_hp
	hp_change.emit(current_hp, max_hp)
	var player = get_tree().get_first_node_in_group("player")
	if player != null && player.has_signal("player_hit") == true:
		player.player_hit.connect(_on_player_hit)

func spawn_projectile_pickups():
	if projectile_pickup != null:
		var pickup = projectile_pickup.instantiate()
		get_tree().current_scene.add_child(pickup)
		var x = randf_range(-120.0, 120.0)
		var y = randf_range(18.0, 66.0)
		pickup.global_position = Vector2(x, y)

func check_wave_finished():
	if wave_active == true && wave_spawning_done == true && current_status != Status.DEAD:
		var boss_attacks = get_tree().get_nodes_in_group("boss_attacks")
		if boss_attacks.is_empty():
			wave_active = false
			if player_hit_in_wave == false:
				spawn_projectile_pickups()

func _physics_process(_delta: float) -> void:
	velocity.y = 0
	if current_status == Status.MOVE:
		if direction == true:
			if current_phase == Phase.PHASE_1:
				velocity.x = speed
			if current_phase == Phase.PHASE_2:
				velocity.x = speed2
			if current_phase == Phase.PHASE_3:
				velocity.x = speed3
		else:
			if current_phase == Phase.PHASE_1:
				velocity.x = -speed
			if current_phase == Phase.PHASE_2:
				velocity.x = -speed2
			if current_phase == Phase.PHASE_3:
				velocity.x = -speed3
	else:
		velocity.x = 0
	move_and_slide()
	if velocity.x > 0:
		if animation.current_animation != "Walk" or animation.get_playing_speed() >= 0:
			animation.play_backwards("Walk")
	elif velocity.x < 0:
		if animation.current_animation != "Walk" or animation.get_playing_speed() <= 0:
			animation.play("Walk")
	else:
		if animation.current_animation!="Idle" && current_status != Status.ATTACK && current_status != Status.PHASE_CHANGE:
			animation.play("Idle")
	if position.x <= min_x:
		position.x = min_x
		direction = true
	elif position.x >= max_x:
		position.x = max_x
		direction = false
	check_wave_finished()

func _unhandled_input(_event: InputEvent) -> void:
	pass


func _on_attacktimer_timeout() -> void:
	if current_status != Status.MOVE or wave_active == true:
		return
	current_status = Status.TELEGRAPH
	sprites.modulate = Color.YELLOW
	await get_tree().create_timer(0.4).timeout
	if current_status != Status.TELEGRAPH:
		return
	current_status = Status.ATTACK
	sprites.modulate = base_color
	wave_active = true
	wave_spawning_done = false
	player_hit_in_wave = false
	await perform_attack()
	if current_status != Status.DEAD:
		wave_spawning_done = true
	if current_status == Status.ATTACK:
		current_status = Status.MOVE

func spawn_projectile(dir: Vector2):
	if projectile == null:
		return
	var shot = projectile.instantiate()
	get_tree().current_scene.add_child(shot)
	shot.global_position = global_position + Vector2(0,20)
	shot.direction = dir
	
func perform_attack():
	var player = get_tree().get_first_node_in_group("player")
	var boss_position = global_position + Vector2(0,20)
	var attack_dir: Vector2
	if player != null:
		attack_dir = (player.global_position - boss_position).normalized()
	else:
		attack_dir = Vector2.DOWN
	if current_phase == Phase.PHASE_1:
		animation.play("shoot")
		for i in range(5):
				if current_status != Status.ATTACK:
					return
				spawn_projectile(attack_dir)
				await get_tree().create_timer(0.12).timeout
		animation.play("RESET")
		animation.advance(0)
	elif current_phase == Phase.PHASE_2:
		if big_projectile == null:
			return
		var bomb = big_projectile.instantiate()
		get_tree().current_scene.add_child(bomb)
		bomb.global_position = boss_position
		bomb.direction = attack_dir
		if player != null:
			var dist = boss_position.distance_to(player.global_position) + 10.0
			bomb.max_distance = clamp(dist, 60.0, 140.0)
	elif current_phase == Phase.PHASE_3:
		if laser_drone == null:
			return
		var offsets: Array[Vector2] = [
			Vector2(-35,-35),
			Vector2(35,-35),
			Vector2(-35,35),
			Vector2(35,35) 
			]
		for offset in offsets:
			var drone = laser_drone.instantiate()
			get_tree().current_scene.add_child(drone)
			drone.global_position = boss_position
			drone.corner_offset = offset
			drone.fallback_center = Vector2(0,38)
