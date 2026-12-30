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
var direction: bool = false #true pa labi #false pa kreisi
var current_hp: float
var invincible: bool = false 
var base_color = Color.WHITE
@onready var animation: AnimationPlayer = $AnimationPlayer
@onready var sprites: Node2D = $Sprites

enum Phase{PHASE_1, PHASE_2, PHASE_3}
enum Status{MOVE, PHASE_CHANGE, DEAD}
var current_phase: Phase = Phase.PHASE_1
var current_status: Status = Status.MOVE

func change_phase(new_phase: Phase):
	current_phase = new_phase
	phase_change.emit(current_phase)
	if new_phase == Phase.PHASE_2:
		base_color = Color.ORANGE
	elif new_phase == Phase.PHASE_3:
		base_color = Color.ORANGE_RED
	invincible = true
	current_status = Status.PHASE_CHANGE
	sprites.modulate = Color.RED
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
		current_hp=0
		current_status = Status.DEAD
		hp_change.emit(current_hp, max_hp)
		dead.emit()
		print("Miris!")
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
	
func _ready() -> void:
	current_hp = max_hp
	hp_change.emit(current_hp, max_hp)
	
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
		animation.play_backwards("Walk")
	elif velocity.x < 0:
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

func _unhandled_input(_event: InputEvent) -> void:
	if Input.is_action_just_pressed("ui_accept"):
		take_damage(35)
		print(current_hp)
		print(current_phase)
