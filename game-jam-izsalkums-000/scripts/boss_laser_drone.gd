extends Node2D

@export var fly_speed: float = 600.0
@export var damage: float = 20.0
@export var fly_duration: float = 0.55
@export var telegraph_duration: float = 0.6
@export var fire_duration: float = 0.25

enum Status {FLYING, TELEGRAPH, FIRE}
var current_status: Status = Status.FLYING
var timer: float = 0.0
var laser_target: Vector2
var has_hit: bool = false
var corner_offset: Vector2
var fallback_center: Vector2 = Vector2(0, 38)
@onready var laser_pivot: Node2D = $LaserPivot
@onready var line_2d: Line2D = $LaserPivot/Line2D
@onready var laser_hitbox: Area2D = $LaserPivot/LaserHitbox

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	laser_pivot.visible = false
	laser_hitbox.monitoring = false

func _physics_process(delta: float) -> void:
	timer += delta
	if current_status == Status.FLYING:
		var player = get_tree().get_first_node_in_group("player")
		var target_center: Vector2
		if player != null:
			target_center = player.global_position
		else:
			target_center = fallback_center
		var target = target_center + corner_offset
		global_position = global_position.move_toward(target, fly_speed * delta)
		if timer >= fly_duration:
			timer = 0.0
			current_status = Status.TELEGRAPH
			laser_target = target_center
			laser_pivot.look_at(laser_target)
			laser_pivot.visible = true
			line_2d.width = 1.5
			line_2d.default_color = Color(1, 0.2, 0.2, 0.5)
	elif current_status == Status.TELEGRAPH:
		if timer >= telegraph_duration:
			current_status = Status.FIRE
			timer = 0.0
			line_2d.width = 12.0
			line_2d.default_color = Color.WHITE
			laser_hitbox.monitoring = true
	elif current_status == Status.FIRE:
		if timer >= fire_duration:
			queue_free()


func _on_laser_hitbox_body_entered(body: Node2D) -> void:
	if has_hit == false && body.is_in_group("player") && body.has_method("take_damage"):
		has_hit = true
		body.take_damage(damage)
