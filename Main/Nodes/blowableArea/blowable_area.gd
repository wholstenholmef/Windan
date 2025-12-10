class_name blowableArea
extends Area2D

var space_state : PhysicsDirectSpaceState2D

signal start_receiving_wind
signal stop_receiving_wind

var is_receiving_wind := false
var current_wind_force : float = 0.0
var wind_force_direction : int = 1.0
var wind_force_intensity : float = 0.0
var max_wind_force : float = 2.5

func _ready() -> void:
	space_state = get_world_2d().direct_space_state

func _on_area_entered(area: Area2D) -> void:
	if area is not windArea:
		return
	if check_if_wind_blocked(self.global_position, area.global_position):
		return
	is_receiving_wind = true
	var wind_area : windArea = area
	var relative_wind_position_x : float = self.global_position.x - wind_area.global_position.x
	wind_force_direction = sign(relative_wind_position_x)
	wind_force_intensity = (wind_area.max_area_size_x - abs(relative_wind_position_x)) * wind_force_direction
	max_wind_force = abs(remap(wind_force_intensity, 0, wind_area.max_area_size_x, 2.5, 75))
	start_receiving_wind.emit(wind_force_intensity, wind_force_direction, max_wind_force)

func _on_area_exited(area: Area2D) -> void:
	if area is not windArea:
		return
	stop_receiving_wind.emit()

func check_if_wind_blocked(origin : Vector2, target : Vector2) -> bool:
	var parameters := PhysicsRayQueryParameters2D.new()
	parameters.from = origin
	parameters.to = target
	var result := space_state.intersect_ray(parameters)
	if result:
		return true
	return false
