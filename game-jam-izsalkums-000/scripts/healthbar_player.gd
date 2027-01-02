#liela daļa nemta no boss bar script
extends CanvasLayer

@onready var progress_bar: ProgressBar = $Control/ProgressBar
@onready var ammo_label: Label = $Control/AmmoLabel

func _on_ammo_changed(amount: int):
	ammo_label.text = "Ammo: " + str(amount)
#changes the hp when taken damage
func _on_hp_change(HP: float, MaxHp: float):
	progress_bar.max_value = MaxHp
	progress_bar.value = HP

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var player = get_tree().get_first_node_in_group("player")
	if player != null:
		player.hp_change_player.connect(_on_hp_change)
		player.ammo_changed.connect(_on_ammo_changed)
		_on_ammo_changed(player.projectile_count)
		progress_bar.max_value = player.MaxHP
		progress_bar.value = player.current_hp
		if player.current_hp <= 0:
			progress_bar.value = player.MaxHP
