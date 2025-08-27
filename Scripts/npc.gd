class_name NPC
extends CharacterBody3D

# exports
@export var player: Player
@export var nav_agent: NavigationAgent3D
@export var mesh: MeshInstance3D
@export var game: Game
# vars
var is_angry := false
var speed := 10.0
# consts

# onreadys
@onready var shock: Timer = $shock
@onready var material_override: StandardMaterial3D = StandardMaterial3D.new()


func _process(delta: float) -> void:
	if !game.playing:
		return
	if is_angry:
		nav_agent.target_position = player.global_position
		var dir	:= Vector3.ZERO
		dir = (nav_agent.get_next_path_position() - global_position).normalized()
		velocity = velocity.lerp(dir * speed, delta)
	move_and_slide()
	
func _interact() -> void:
	shock.start()
	material_override.albedo_color = Color.CORAL
	mesh.material_override = material_override
	

func _on_shock_timeout() -> void:
	is_angry = true
	material_override.albedo_color = Color.RED
	mesh.material_override = material_override


func _on_area_3d_body_entered(body: Node3D) -> void:
	if (body is Player or body is Device) and is_angry:
		on_capturing_player()

func on_capturing_player():
	player.is_holding = false
	player.been_punched += 1
	get_parent().queue_free()
