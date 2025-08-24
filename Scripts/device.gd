@tool
class_name Device
extends StaticBody3D

@export var npc_owner: NPC
@export var player: Player

var is_ddg: bool = false
var captured: bool = false
@onready var surface: MeshInstance3D = $surface

func _ready():
	var num = randi() % 100 + 1
	if num > 80:
		is_ddg = true
	# Clear the viewport.
	var viewport: SubViewport = $SubViewport
	$SubViewport.set_clear_mode(SubViewport.CLEAR_MODE_ONCE)

	# Retrieve the texture and set it to the viewport quad.
	surface.material_override.albedo_texture = viewport.get_texture()
	
func _physics_process(delta: float) -> void:
	if captured:
		global_position = player.get_device().global_position
		rotation = player.rotation

func interact():
	if !captured and !player.is_holding:
		npc_owner._interact()
		captured = true
		player.is_holding = true
		player.device = self
		
