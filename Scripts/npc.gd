class_name NPC
extends CharacterBody3D

signal queue_freed(look_pos: Vector3)
# exports
@export var nav_agent: NavigationAgent3D
@export var mesh: MeshInstance3D
# vars
var is_angry := false
var speed := 10.0
var device: Device
var look_dir: Vector3
var init_dest: Vector3
var shocked := false
# consts

# onreadys
@onready var marker_3d: Marker3D = $Marker3D
@onready var shock: Timer = $shock
@onready var material_override: StandardMaterial3D = StandardMaterial3D.new()
@onready var game: Game = $"../../.."
@onready var player: Player = $"../../../Player"
@onready var ray_cast_3d: RayCast3D = $RayCast3D

func _ready() -> void:
	device = get_parent().get_child(1)
	init_dest = nav_agent.target_position

func _process(delta: float) -> void:
	if !game.playing:
		return
	var dir	:= Vector3.ZERO
	if !is_on_floor():
		velocity += get_gravity() * delta
	if is_angry:
		nav_agent.target_position = player.global_position
	elif !shocked:
		device.global_position = marker_3d.global_position
		device.global_rotation = global_rotation
	dir = (nav_agent.get_next_path_position() - global_position).normalized()
	velocity = lerp(velocity, speed * dir, delta)
	
	look_at(Vector3(dir.x, 1.0, dir.z))
	if init_dest.distance_to(global_position) < 1:
		look_at(look_dir)
	#if is_angry:
		#look_at(dir)
	#if global_position.distance_to(look_dir) and !is_angry:
		#global_position = lerp(global_position, look_dir, delta)
	if ray_cast_3d.is_colliding():
		var body = ray_cast_3d.get_collider()
		if body is Door:
			body.open_n_close()
			
	move_and_slide()
	
func _interact() -> void:
	device.global_position = player.get_device().global_position
	shock.start()
	shocked = true
	material_override.albedo_color = Color.CORAL
	mesh.material_override = material_override
	

func _on_shock_timeout() -> void:
	is_angry = true
	shocked = false
	material_override.albedo_color = Color.RED
	mesh.material_override = material_override

func _on_area_3d_body_entered(body: Node3D) -> void:
	if is_angry:
		if (body is Player):
			on_capturing_player()
		#if (body is Device):
			#if body.captured:
				#on_capturing_player()
	else:
		if (body is Player):
			var dir = (global_position - body.global_position).normalized()
			velocity += -dir * speed

func on_capturing_player():
	player.is_holding = false
	player.been_punched += 1
	print("Captured")
	queue_freed.emit(look_dir)
	get_parent().queue_free()
