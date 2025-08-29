class_name Wanderer
extends CharacterBody3D

@onready var timer: Timer = $Timer
@onready var nav_agent: NavigationAgent3D = $NavigationAgent3D
@onready var wanderer_dests: Node3D = $"../../WandererDestinations"

var speed:= 7.0

func _ready() -> void:
	global_position = wanderer_dests.get_children().pick_random().global_position
	nav_agent.target_position = wanderer_dests.get_children().pick_random().global_position
	
	timer.start()
	$CollisionShape3D.disabled = false
	print(global_position)

func _process(delta: float) -> void:
	var dir	:= Vector3.ZERO
	dir = (nav_agent.get_next_path_position() - global_position).normalized()
	velocity = lerp(velocity, speed * dir, delta)
	look_at(Vector3(dir.x, 1.0, dir.z))
	if global_position.distance_to(Vector3.ZERO) < 10:
		queue_free()
	move_and_slide()
	
func _on_timer_timeout() -> void:
	nav_agent.target_position = wanderer_dests.get_children().pick_random().global_position
	timer.start()
 
