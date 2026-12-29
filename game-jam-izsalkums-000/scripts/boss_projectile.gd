extends Area2D

@export var speed: float = 120.0
@export var damage: float = 15.0
@export var direction = Vector2.DOWN

func _physics_process(delta) -> void:
	position += direction.normalized() * speed * delta


func _on_body_entered(body: Node2D) -> void:
	if body.has_method("take_damage") && body.is_in_group("player"):
		body.take_damage(damage)
	queue_free()	


func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	queue_free()
