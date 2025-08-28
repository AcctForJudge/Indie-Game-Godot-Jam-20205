class_name Door
extends StaticBody3D

var opened := false
@onready var anim_player: AnimationPlayer = $AnimationPlayer

func interact() -> void:
	if not opened:
		anim_player.play("open")
		opened = true
	else:
		anim_player.play("close")
		opened = false

func open_n_close()->void:
	if not opened:
		anim_player.play("open-and-close")

func close() -> void:
	anim_player.play("close")
	opened = false
