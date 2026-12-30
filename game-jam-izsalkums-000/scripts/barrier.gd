extends StaticBody2D

func _on_boss_dead():
	queue_free()
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var boss = get_tree().get_first_node_in_group("boss")
	if boss != null:
		boss.dead.connect(_on_boss_dead)
