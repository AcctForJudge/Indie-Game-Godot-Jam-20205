class_name NPC
extends CharacterBody3D

# exports
@export var player: Player
@export var nav_agent: NavigationAgent3D
@export var mesh: MeshInstance3D
@onready var shock: Timer = $shock
# vars
var is_angry := false
var speed := 10.0

# consts

# onreadys


func _process(delta: float) -> void:
	if is_angry:
		nav_agent.target_position = player.global_position
		var dir	:= Vector3.ZERO
		dir = (nav_agent.get_next_path_position() - global_position).normalized()
		velocity = velocity.lerp(dir * speed, delta)
	move_and_slide()
	
func _interact() -> void:
	shock.start()
	mesh.mesh.surface_get_material(0).albedo_color = Color.CORAL
	

func _on_shock_timeout() -> void:
	is_angry = true
	mesh.mesh.surface_get_material(0).albedo_color = Color.RED


func _on_area_3d_body_entered(body: Node3D) -> void:
	if (body is Player or body is Device) and is_angry:
		on_capturing_player()

func on_capturing_player():
	player.is_holding = false
	get_parent().queue_free()
