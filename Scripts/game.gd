class_name Game
extends Node3D

var playing := false
var score : float = 0.0 # some calc with time and ddgs captured (player script)
var init:= true
# game timer 
@onready var timer: Timer = $Timer
@onready var player: Player = $Player
@onready var ddg_captured_shower_2: Label = $"UI/Game Over/MarginContainer/VBoxContainer/DDGs/DDGCapturedShower2"
@onready var captured_shower_2: Label = $"UI/Game Over/MarginContainer/VBoxContainer/Captured/CapturedShower2"
@onready var score_shower_2: Label = $"UI/Game Over/MarginContainer/VBoxContainer/Score/ScoreShower2"
@onready var rating_shower_2: Label = $"UI/Game Over/MarginContainer/VBoxContainer/Rating/RatingShower2"
@onready var score_label: Label = $UI/Score/Label
@onready var police: Police = $Police
@onready var camera_3d: Camera3D = $Camera3D
@onready var animation_playerh: AnimationPlayer = $"BarStaff/character-h2/AnimationPlayer"
@onready var animation_playerg: AnimationPlayer = $"BarStaff/character-g3/AnimationPlayer"
@onready var music: AudioStreamPlayer = $Audios/Music


func _ready():
	for child in $NPCS.get_children():
		var npc: NPC = child.get_child(0)
		var device: Device = child.get_child(1)
		npc.player = $Player
		device.player = $Player
		device.npc_owner = npc
		npc.game = self
	animation_playerg.animation_finished.connect(reset_anim.bind(animation_playerg))
	animation_playerh.animation_finished.connect(reset_anim.bind(animation_playerh))
	animation_playerg.play("interact-right")
	animation_playerh.play("idle")
		
func reset_anim(anim, anim_player):
	anim_player.play(anim)
	
func _on_timer_timeout() -> void:
	game_over()
	
func _on_play_pressed() -> void:
	if init:
		timer.start()
		init = false
	player.capture_mouse()
		
func game_over():
	var time_left = timer.time_left
	score = max(0, int(player.ddgs_captured * 100 - player.been_punched * 50) / (time_left + 1))
	ddg_captured_shower_2.text = str(player.ddgs_captured)
	captured_shower_2.text = str(player.been_punched)
	score_shower_2.text = str(score)
	rating_shower_2.text = rate_score(score, time_left)
	playing = false
	player.release_mouse()

	
func rate_score(s: int, t: float) -> String:
	# 1 ddg captured per 25s, not been punched
	var rate = 35 # 1 per 35s
	var ideal: int = int(timer.wait_time / rate * 100 ) / (t + 1)
	
	if s >= 0.9 * ideal:
		return "A+"
	elif s >= 0.8 * ideal:
		return "A"
	elif s >= 0.7 * ideal:
		return "B+"
	elif s >= 0.6 * ideal:
		return "B"
	elif s >= 0.5 * ideal:
		return "C+"
	elif s >= 0.4 * ideal:
		return "C"
	elif s >= 0.3 * ideal:
		return "D+"
	elif s >= 0.2 * ideal:
		return "D"
	return "F"


func _on_ui_play_again() -> void:
	playing = true
	score = 0
	timer.start()
	score_label.text = "Devices Captured: 0"
	init = true
	player.reset()
	player.capture_mouse()
	police.reset()
	$"Door/door-rotate-round-a2/door-rotate-round-a/door/Door".close()
	$Spawns.reset()
