extends CanvasLayer

@onready var progress_bar: ProgressBar = $Control/ProgressBar

func _on_boss_hp_change(hp: float, max_hp: float):
	progress_bar.max_value = max_hp
	progress_bar.value = hp

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var boss = get_tree().get_first_node_in_group("boss")
	if boss != null:
		boss.hp_change.connect(_on_boss_hp_change)
		progress_bar.max_value = boss.max_hp
		progress_bar.value = boss.current_hp
		if boss.current_hp <= 0:
			progress_bar.value = boss.max_hp
