extends Area2D

@export var speed: float = 100.0
@export var damage: float = 30.0
@export var direction = Vector2.DOWN
@export var max_distance: float = 100.0
@export var small_projectile: PackedScene
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
var traveled: float = 0.0
var has_exploded: bool = false

func _ready() -> void:
	animated_sprite_2d.modulate = Color.DARK_ORANGE

func _physics_process(delta: float) -> void:
	var step = speed * delta
	position += direction.normalized() * step
	traveled += step
	if traveled >= max_distance:
		explode()
	elif traveled >= max_distance - 15.0:
		animated_sprite_2d.modulate = Color.RED
	
func explode():
	if has_exploded == true:
		return
	has_exploded = true
	if small_projectile != null:
		for i in range(8):
			var shard = small_projectile.instantiate()
			var angle = deg_to_rad(i * 45)
			get_tree().current_scene.add_child.call_deferred(shard)
			shard.global_position = global_position
			shard.direction = Vector2.RIGHT.rotated(angle)
			shard.scale = Vector2(0.6, 0.6)
			shard.damage = 10.0
		queue_free()

func _on_body_entered(body: Node2D) -> void:
	if body.has_method("take_damage") && body.is_in_group("player"):
		body.take_damage(damage)
		queue_free()
	else:
		explode()


func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	queue_free()
