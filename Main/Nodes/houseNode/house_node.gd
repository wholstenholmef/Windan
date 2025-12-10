extends Node2D

var tweener : Tween
@onready var house_sprite_front : Sprite2D = $houseSpriteFront
@onready var black_background : ColorRect = $CanvasLayer/blackBackground

func _ready() -> void:
	house_sprite_front.modulate.a = 1
	black_background.modulate.a = 0

func _on_mask_area_body_entered(body: Node2D) -> void:
	if body is not Player:
		return
	globalMusicNode.play_subtrack(0)
	if tweener:
		tweener.kill()
	tweener = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD).set_parallel()
	tweener.tween_property(house_sprite_front, "modulate:a", 0, 1)
	tweener.tween_property(black_background, "modulate:a", 1, 1)
	
func _on_mask_area_body_exited(body: Node2D) -> void:
	if body is not Player:
		return
	globalMusicNode.stop_subtrack()
	if tweener:
		tweener.kill()
	tweener = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD).set_parallel()
	tweener.tween_property(house_sprite_front, "modulate:a", 1, 1)
	tweener.tween_property(black_background, "modulate:a", 0, 1)
