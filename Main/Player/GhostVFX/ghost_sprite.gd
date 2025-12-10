class_name GhostSprite2D
extends Sprite2D

func _ready() -> void:
	top_level = true

func start(shine_color := Color("8E48BF", 0.5), after_shine_color := Color("3336A3"), start_delay := 0.3, vanish_time := 0.5) -> void:
	self.show()
	self.modulate = shine_color
	await get_tree().create_timer(start_delay).timeout
	var tweener : Tween = create_tween()
	tweener.tween_property(self, "modulate", after_shine_color, vanish_time/2)
	tweener.tween_property(self, "modulate:a", 0, vanish_time)
	await tweener.finished
	self.hide()
