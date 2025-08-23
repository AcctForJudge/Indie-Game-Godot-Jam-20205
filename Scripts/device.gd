class_name Device
extends StaticBody3D

@export var npc_owner: NPC
@export var player: Player

var is_ddg: bool = false
var captured: bool = false

func _ready():
	var num = randi() % 100 + 1
	if num > 80:
		is_ddg = true
		
func _physics_process(delta: float) -> void:
	if captured:
		global_position = player.get_device().global_position
		rotation = player.rotation

func interact():
	if !captured:
		npc_owner._interact()
		captured = true
		player.is_holding = true
		player.device = self
