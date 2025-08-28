extends Node3D
@onready var look_dir: Node3D = $"../LookDir"
@onready var des: Node3D = $"../Destinations"

var npcs: Array
var destinations: Array
var look_dirs: Array
var busy: Array
var free: Array

func _ready() -> void:
	
	destinations = des.get_children()
	look_dirs = look_dir.get_children()
	npcs = get_children()
	for child in destinations:
		free.append(child)
		busy.append(null)


func _on_spawns_spawned(pair: Node3D) -> void:
	var npc: NPC = pair.get_child(0)
	npc.queue_freed.connect(_on_npc_queue_freed)
	var c = 0
	for child in destinations:
		if free[c]:
			npc.nav_agent.target_position = child.global_position
			npc.look_dir = look_dirs[c].global_position
			busy[c] = child.global_position
			free[c] = null
			break
		c += 1

func _on_npc_queue_freed(look_dir: Vector3):
	var c = 0
	for dir in look_dirs:
		if dir.global_position == look_dir:
			free[c] = destinations[c].global_position
			busy[c] = null
		c += 1

func reset():
	for child in get_children():
		child.queue_free()
	for child in destinations:
		busy.append(null)
		free.append(child.global_position)
