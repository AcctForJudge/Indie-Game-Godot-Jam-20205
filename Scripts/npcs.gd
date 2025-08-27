extends Node3D
@onready var look_dir: Node3D = $"../LookDir"
@onready var des: Node3D = $"../Destinations"
var npcs: Array
var destinations: Array
var look_dirs: Array
var checker: Dictionary[Vector3, bool]

func _ready() -> void:
	destinations = des.get_children()
	look_dirs = look_dir.get_children()
	npcs = get_children()
	for child in destinations:
		checker[child.global_position] = false


func _on_spawns_spawned(pair: Node3D) -> void:
	var npc: NPC = pair.get_child(0)
	var c = 0
	for child in destinations:
		if !checker[child.global_position]:
			npc.nav_agent.target_position = child.global_position
			checker[child.global_position] = true
			npc.look_dir = look_dirs[c].global_position
			break
		c += 1
