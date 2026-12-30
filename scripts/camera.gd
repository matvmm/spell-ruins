extends Camera2D

var shake_intensity: float = 0.0
var shake_duration: float = 0.0
var shake_timer: float = 0.0


func shake(intensity: float = 2.0, duration: float = 0.3):
	shake_intensity = intensity
	shake_duration = duration
	shake_timer = duration

func _process(delta):
	if shake_timer > 0.0:
		shake_timer -= delta
		var current_intensity = shake_intensity * (shake_timer / shake_duration)
		offset = Vector2(
			rand_range(-current_intensity, current_intensity),
			rand_range(-current_intensity, current_intensity)
		)
		rotation = rand_range(-current_intensity, current_intensity)*0.01
	else:
		offset = lerp(offset, Vector2.ZERO, 0.2 * delta)
		rotation = lerp(rotation, 0.0, 0.2 * delta)
