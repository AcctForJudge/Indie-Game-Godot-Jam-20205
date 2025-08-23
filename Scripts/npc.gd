class_name NPC
extends CharacterBody3D

# exports
@export var player: Player
@export var nav_agent: NavigationAgent3D
@export var mesh: MeshInstance3D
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
	is_angry = true
	var material: BaseMaterial3D = mesh.mesh.surface_get_material(0)
	material.albedo_color = Color.RED
