class_name musicNote
extends Area2D

@export var pitch_multiplier : float = 1.0

var collected : bool = false

@onready var pickup_sfx : AudioStreamPlayer2D = %pickupSFX
@onready var animation_play : AnimationPlayer = %AnimationPlayer

func play_sound() -> void:
	pickup_sfx.pitch_scale = 1 * pitch_multiplier
	pickup_sfx.play()
	animation_play.play("spin")
