extends Node3D

signal spawned(pair: Node3D)

@export var npcs: Node3D 

var children: Array
var pair_scene = preload("res://Scenes/pair.tscn")

const max_pairs = 15

@onready var timer: Timer = $Timer


func _ready() -> void:
	children = get_children()
	children.pop_back()

	for i in range(randi() % 6 + 4):
		spawn()
	timer.start(randi() % 10 + 5)

	

func spawn():
	if len(npcs.get_children()) > max_pairs:
		return
	var pair = pair_scene.instantiate()
	pair.position = children.pick_random().global_position
	pair.get_child(0).game = get_parent()
	npcs.add_child.call_deferred(pair)
	spawned.emit(pair)



func _on_timer_timeout() -> void:
	spawn()
	timer.start(randi() % 10 + 5)
	
	
func reset():
	for child in npcs.get_children():
		child.queue_free()
	for i in range(randi() % 6 + 3):
		spawn()
	timer.start(randi() % 10 + 5)
