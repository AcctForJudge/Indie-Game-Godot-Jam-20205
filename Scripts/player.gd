# ProtoController v1.0 by Brackeys
# CC0 License
# Intended for rapid prototyping of first-person games.
# Happy prototyping
class_name Player
extends CharacterBody3D

@export_group("Speeds")
## Look around rotation speed.
@export var look_speed : float = 0.002
## Normal speed.
@export var base_speed : float = 7.0
## Speed of jump.
@export var jump_velocity : float = 3.5


var mouse_captured : bool = false
var look_rotation : Vector2
var time: float = 0.0
var item: Device
var is_holding := false
var can_move := false
var device: Device
var ddgs_captured : int = 0
var been_punched : int = 0
var init_pos: Vector3
var init_rot: Vector3

const bobf := 2
const boba := 0.1

## IMPORTANT REFERENCES
@onready var head: Node3D = $Head
@onready var collider: CollisionShape3D = $CollisionShape3D
@onready var interacter: RayCast3D = $Head/Camera3D/RayCast3D
@onready var interact_ui: Panel = $CanvasLayer/Panel
@onready var cam: Camera3D = $Head/Camera3D
@onready var device_position: Marker3D = $"Device Position"
@onready var game: Node3D = $".."
@onready var pointer: Label = $CanvasLayer/Pointer

func reset():
	can_move = false
	is_holding = false
	time = 0.0
	ddgs_captured = 0
	been_punched = 0
	global_position = init_pos
	global_rotation = init_rot
	
	
func _ready() -> void:
	look_rotation.y = rotation.y
	look_rotation.x = head.rotation.x
	init_pos = global_position
	init_rot = global_rotation

func _unhandled_input(event: InputEvent) -> void:
	if !game.playing:
		return
		
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		capture_mouse()
	if Input.is_key_pressed(KEY_ESCAPE):
		release_mouse()
	
	if mouse_captured and event is InputEventMouseMotion:
		rotate_look(event.relative)

func _physics_process(delta: float) -> void:
	if !game.playing:
		pointer.hide()
		return

	pointer.show()
	time += delta * velocity.length() * float(is_on_floor())
	if not is_on_floor():
		velocity += get_gravity() * delta
		
	if can_move:
		handle_interactions()

		if Input.is_action_pressed("jump") and is_on_floor():
			velocity.y = jump_velocity

		var input_dir := Input.get_vector("left","right","forward","backward")
		var move_dir := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
		if move_dir:
			velocity.x = move_dir.x * base_speed
			velocity.z = move_dir.z * base_speed
		else:
			velocity.x = move_toward(velocity.x, 0, base_speed)
			velocity.z = move_toward(velocity.z, 0, base_speed)
	else:
		velocity.x = move_toward(velocity.x, 0, base_speed)
		velocity.z = move_toward(velocity.z, 0, base_speed)
		interact_ui.hide()
	cam.transform.origin = bob_head(time)
	move_and_slide()

## Bobbing animation when moving
func bob_head(time: float) -> Vector3:
	var pos := Vector3.ZERO
	pos.x = cos(time * bobf / 2) * boba
	pos.y = sin(time * bobf) * boba
	return pos
	
## interaction handler
func handle_interactions() -> void:
	interact_ui.hide()
	if interacter.is_colliding():
		var object = interacter.get_collider()
		if object != null:
			if object.has_method("interact"):
				if object is Device:
					if !object.captured:
						interact_ui.show()
						if Input.is_action_just_pressed("interact"):
							object.interact()
					else:
						interact_ui.hide()
				elif object is Door:
					if !is_holding:
						interact_ui.show()
						if Input.is_action_just_pressed("interact"):
							object.interact()
				elif object is Police:
					interact_ui.show()
					if Input.is_action_just_pressed("interact"):
						object.interact()
			else:
				interact_ui.hide()
			
			
## Rotate us to look around.
## Base of controller rotates around y (left/right). Head rotates around x (up/down).
## Modifies look_rotation based on rot_input, then resets basis and rotates by look_rotation.
func rotate_look(rot_input : Vector2):
	look_rotation.x -= rot_input.y * look_speed
	look_rotation.x = clamp(look_rotation.x, deg_to_rad(-90), deg_to_rad(90))
	look_rotation.y -= rot_input.x * look_speed
	transform.basis = Basis()
	rotate_y(look_rotation.y)
	head.transform.basis = Basis()
	head.rotate_x(look_rotation.x)


func capture_mouse():
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	mouse_captured = true


func release_mouse():
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	mouse_captured = false


func get_device() -> Marker3D:
	return device_position
