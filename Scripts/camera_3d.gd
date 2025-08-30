extends Camera3D
@onready var game: Game = $".."

var t := 0.0
var amp := 0.6
var freq := 0.3
var init_rot

func _ready() -> void:
	init_rot = rotation.y
func _process(delta: float) -> void:
	if game.playing:
		return
	rotation.y = lerp(rotation.y, init_rot + sin(t * freq) * amp, delta)
	t += delta
