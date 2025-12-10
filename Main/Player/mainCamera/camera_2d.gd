class_name mainCamera
extends Camera2D

@export var target : NodePath
@export var override_player_targeting := false
var player_node : Player

var indeterminate := false
var target_instance : Node2D
var zoom_tween : Tween

var is_fixed := false
var fixed_zoom := false

func _ready() -> void:
	top_level = true
	reset_smoothing()
	target_instance = get_node_or_null(target)
	player_node = get_tree().get_first_node_in_group("Player")

func set_fixed_zoom(zoom_level := 1.0, fixed_state := true) -> void:
	is_fixed = fixed_state
	fixed_zoom = fixed_state
	if zoom_tween:
		zoom_tween.kill()
	zoom_tween = create_tween()
	zoom_tween.tween_property(self, "zoom", Vector2(zoom_level, zoom_level), 1)
	
func set_indeterminate(state := false) -> void:
	indeterminate = state

func _physics_process(_delta: float) -> void:
	if indeterminate:
		return
	if !target_instance:
		return
	self.global_position = target_instance.global_position

func retarget_nodepath(nodepath : NodePath) -> void:
	var instance : Node2D = get_node_or_null(nodepath)
	retarget(instance)

func retarget(new_target : Node2D) -> void:
	if !new_target:
		return
	if new_target is cameraMarker:
		var camera_marker : cameraMarker = new_target
		new_target = camera_marker.get_marker()
		tween_zoom(camera_marker.zoom_level, 1.0)
		is_fixed = true
	if new_target is Player:
		if override_player_targeting:
			return
		is_fixed = false
	target_instance = new_target
	
func tween_zoom(zoom_level := 1.0, transition_duration : float = 2) -> void:
	if fixed_zoom:
		return
	if is_fixed:
		return
	if zoom_tween:
		zoom_tween.kill()
	zoom_tween = create_tween()
	zoom_tween.tween_property(self, "zoom", Vector2(zoom_level, zoom_level), transition_duration)

func _on_area_2d_area_entered(area: Area2D) -> void:
	if indeterminate:
		return
	if area is cameraMarker:
		var camera_target : cameraMarker = area
		retarget(camera_target)

func _on_area_2d_area_exited(area: Area2D) -> void:
	if indeterminate:
		return
	if area is cameraMarker:
		if override_player_targeting == false:
			retarget(player_node)
			tween_zoom(1.0, 2.5)
