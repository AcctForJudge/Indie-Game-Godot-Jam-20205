#@tool
class_name Device
extends StaticBody3D

@export var npc_owner: NPC
@export var player: Player

var is_ddg: bool = false
var captured: bool = false
var is_showing: bool = false

@onready var show_sprite: Timer = $"Show Sprite"
@onready var label: Label = $SubViewport/Panel/Label
@onready var surface: MeshInstance3D = $surface
@onready var sprite_2d: Sprite2D = $SubViewport/Panel/Label/Sprite2D

func _ready():
	var num = randi() % 100 + 1
	if num > 50:
		is_ddg = true
		sprite_2d.texture = load("res://Assets/Pictures/2025-08-24 11.05.47 duckduckgo.com e821ce8bede3.jpg")
	else:
		sprite_2d.texture = load("res://Assets/Pictures/Screenshot 2025-08-24 192733.png")
	# Clear the viewport.
	var viewport: SubViewport = $SubViewport
	viewport.set_clear_mode(SubViewport.CLEAR_MODE_ONCE)
	
	# Retrieve the texture and set it to the viewport quad.
	surface.material_override.albedo_texture = viewport.get_texture()
	show_sprite.start(randi() % 15 + 5)
	printt(self, is_ddg)
	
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

func _on_show_sprite_timeout() -> void:
	var t = randi() % 15 + 5
	if is_showing:
		label.show()
	else:
		label.hide()
	is_showing = !is_showing
	show_sprite.start(t)


	
