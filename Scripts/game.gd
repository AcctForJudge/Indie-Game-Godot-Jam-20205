class_name Game
extends Node3D

var playing := false
var score : float = 0.0 # some calc with time and ddgs captured (player script)
var init:= true
# game timer 
@onready var timer: Timer = $Timer


func _ready():
	for child in $NPCS.get_children():
		var npc: NPC = child.get_child(0)
		var device: Device = child.get_child(1)
		npc.player = $Player
		device.player = $Player
		device.npc_owner = npc
		npc.game = self
		
	
func _on_timer_timeout() -> void:
	playing = false
	
func _on_play_pressed() -> void:
	if init:
		timer.start()
		init = false
