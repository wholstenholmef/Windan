class_name windDoor
extends Node2D

@export var target_position := Vector2(0, -360)
@export var max_wind_received : int = 100
@export var automatically_close : bool = true
@export var wind_sensibility : float = 1.0

var is_receiving_wind := false
var door_stopped := false
#This value ranges from 0 to 100
var received_wind : int = 0
var mapped_wind : float = 0.0

@onready var frame_door_sprite : Sprite2D = %frameDoor
@onready var death_area_collision : CollisionShape2D = %deathArea.get_node("deathCollisionShape")
@onready var close_door_delay : Timer = %closeDoorDelay

var door_tweener : Tween

func _ready() -> void:
	death_area_collision.set_deferred("disabled", true)

func _physics_process(delta: float) -> void:
	if is_receiving_wind:
		mapped_wind = remap(received_wind, 0, max_wind_received, 0, target_position.y)
	else:
		mapped_wind = lerp(mapped_wind, 0.0, delta * 3)
	frame_door_sprite.position.y += (mapped_wind * wind_sensibility) * delta 
	if target_position.y < 0:
		frame_door_sprite.position.y = clamp(frame_door_sprite.position.y, target_position.y, 0)
	else:
		frame_door_sprite.position.y = clamp(frame_door_sprite.position.y, 0, target_position.y)
		#if automatically_close:
			#mapped_wind = lerp(mapped_wind, 0.0, delta * 3)

func start_receiving_wind() -> void:
	is_receiving_wind = true
	death_area_collision.set_deferred("disabled", true)
	close_door_delay.stop()
	if door_tweener:
		door_tweener.kill()

func stop_receiving_wind() -> void:
	is_receiving_wind = false
	if !automatically_close:
		return
	door_stopped = true
	
	var received_wind_percentage : float = max_wind_received / 10
	if received_wind > received_wind_percentage:
		close_door_delay.wait_time = 3
	else:
		close_door_delay.wait_time = 1.5
	close_door_delay.start()
	door_stopped = false
	

	#if received_wind == 0:
		#return
	#mapped_wind = remap(received_wind, 0, 100, 0, -360)
	#frame_door_sprite.position.y = mapped_wind

func _on_close_door_delay_timeout() -> void:
	death_area_collision.set_deferred("disabled", false)
	if door_tweener:
		door_tweener.kill()
	door_tweener = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	door_tweener.tween_property(frame_door_sprite, "position:y", 0, 1)
	await door_tweener.finished
	death_area_collision.set_deferred("disabled", true)
