#@tool
class_name Device
extends CharacterBody3D

@export var npc_owner: NPC

var is_ddg: bool = false
var captured: bool = false
var is_showing: bool = false

@onready var show_sprite: Timer = $"Show Sprite"
@onready var label: Label = $SubViewport/Panel/Label
@onready var surface: MeshInstance3D = $surface
@onready var sprite_2d: Sprite2D = $SubViewport/Panel/Label/Sprite2D
@onready var player: Player = $"../../../Player"

func _ready():
	var num = randi() % 100 + 1
	if num > 50:
		is_ddg = true
		sprite_2d.texture = load("res://Assets/Pictures/duckduckgo.jpg")
	else:
		sprite_2d.texture = load("res://Assets/Pictures/google.png")
	# Clear the viewport.
	var viewport: SubViewport = $SubViewport
	viewport.set_clear_mode(SubViewport.CLEAR_MODE_ONCE)
	
	# Retrieve the texture and set it to the viewport quad.
	surface.material_override.albedo_texture = viewport.get_texture()
	show_sprite.start(randi() % 5 + 1)
	npc_owner = get_parent().get_child(0)
	#printt(self, is_ddg)
	
func _physics_process(delta: float) -> void:
	if captured:
		global_position = player.get_device().global_position
		rotation = player.rotation
	else:
		if !is_on_floor():
			velocity += get_gravity() * delta
		move_and_slide()

func interact():
	if !captured:
		captured = true
		global_position = player.get_device().global_position
		if player.is_holding:
			player.device.captured = false
		player.is_holding = true
		player.device = self
		npc_owner._interact()
		

func _on_show_sprite_timeout() -> void:
	var t = randi() % 5 + 1
	if is_showing:
		label.show()
	else:
		label.hide()
	is_showing = !is_showing
	show_sprite.start(t)


	
