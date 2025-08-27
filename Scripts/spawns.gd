extends Node3D

signal spawned

@export var npcs: Node3D 

var children: Array
var pair_scene = preload("res://Scenes/pair.tscn")

const max_pairs = 20

@onready var timer: Timer = $Timer

func _ready() -> void:
	children = get_children()
	children.pop_back()
	spawn()

func spawn():
	if len(npcs.get_children()) > max_pairs:
		return
	var pair = pair_scene.instantiate()
	pair.position = children.pick_random().global_position
	pair.get_child(0).game = get_parent()
	npcs.add_child.call_deferred(pair)
	timer.start(randi() % 20 + 10)
	spawned.emit(pair)

func _on_timer_timeout() -> void:
	spawn()
