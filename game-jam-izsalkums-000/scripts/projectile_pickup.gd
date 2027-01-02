extends Area2D

@export var ammo_amount: int = 2
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player") && body.has_method("add_projectiles"):
		body.add_projectiles(ammo_amount)
		queue_free()
		
func  _ready() -> void:
	var tween = create_tween()
	tween.tween_property(animated_sprite_2d, "modulate", Color.GREEN_YELLOW, 0.5)
