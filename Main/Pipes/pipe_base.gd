class_name pipeBase
extends StaticBody2D

var tweener : Tween
@onready var back_sprite : Sprite2D = $backSprite
@onready var front_sprite : Sprite2D = $frontSprite

func reveal_pipe() -> void:
	if tweener:
		tweener.kill()
	tweener = create_tween()
	tweener.tween_property(front_sprite, "modulate:a", 0, 0.25)

func hide_pipe() -> void:
	if tweener:
		tweener.kill()
	tweener = create_tween()
	tweener.tween_property(front_sprite, "modulate:a", 1, 0.5)
