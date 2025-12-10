class_name foliageBase
extends Sprite2D

var space_state : PhysicsDirectSpaceState2D

@export var skew_multiplier := 1.0

var is_receiving_wind := false
var current_wind_force : float = 0.0
var wind_force_direction : int = 1.0
var wind_force_intensity : float = 0.0
var max_wind_force : float = 2.5

var sway_delta := 0.0
var sway_amplitude := 2.5
var sway_frequency := 0.25
var sway_wind_force : float = 0.0

var skew_target := 0.0

func _ready() -> void:
	space_state = get_world_2d().direct_space_state

func _process(delta: float) -> void:
	sway_delta = fmod(sway_delta + delta, 1000.0)
	sway_wind_force = sin(sway_delta * TAU * sway_frequency) * sway_amplitude
	if is_receiving_wind:
		current_wind_force = lerp(current_wind_force, max_wind_force * wind_force_direction, (delta * abs(wind_force_intensity / 100)))
		#sway_amplitude = move_toward(sway_amplitude, 7, delta)
		sway_amplitude = randf_range(4.0, 6.5)
		#sway_frequency = move_toward(sway_frequency, 1, delta)
		sway_frequency = 1
		skew = clamp(skew, deg_to_rad(-max_wind_force - sway_wind_force), deg_to_rad(max_wind_force + sway_wind_force))
	else:
		current_wind_force = lerp(current_wind_force, 0.0, delta * 0.2)
		sway_frequency = 2.5
		#sway_amplitude = move_toward(sway_amplitude, 2.5, delta * 2)
		#sway_frequency = move_toward(sway_frequency, 0.25, delta * 2)
		#sway_amplitude = 2.5
		sway_frequency = 0.25
	skew = deg_to_rad(sway_wind_force + current_wind_force) * skew_multiplier

func _on_blowable_area_start_receiving_wind(wind_intensity:float, wind_direction:int, _max_wind_force:float) -> void:
	is_receiving_wind = true
	wind_force_intensity = wind_intensity
	wind_force_direction = wind_direction
	max_wind_force = _max_wind_force

func _on_blowable_area_stop_receiving_wind() -> void:
	is_receiving_wind = false
