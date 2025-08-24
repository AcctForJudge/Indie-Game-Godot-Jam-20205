extends Node3D
@onready var mesh_instance_3d: MeshInstance3D = $MeshInstance3D

func _ready():
	# Clear the viewport.
	var viewport = $SubViewport
	$SubViewport.set_clear_mode(SubViewport.CLEAR_MODE_ONCE)

	# Retrieve the texture and set it to the viewport quad.
	mesh_instance_3d.material_override.albedo_texture = viewport.get_texture()
	
	for child in $NPCS.get_children():
		var npc: NPC = child.get_child(0)
		var device: Device = child.get_child(1)
		npc.player = $Player
		device.player = $Player
		device.npc_owner = npc
		
