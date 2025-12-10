class_name TurboRing
extends Area2D

@onready var animation_player : AnimationPlayer = %AnimationPlayer

func player_passed() -> void:
	animation_player.play("player_passed")
	await animation_player.animation_finished
	animation_player.play("default")
