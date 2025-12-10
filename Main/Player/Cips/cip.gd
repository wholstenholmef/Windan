class_name Cip
extends AnimatedSprite2D

@export var indeterminate := false

var player_node : Player
var is_sticked := true

var sticked_position := Vector2.ZERO
var position_offset := Vector2.ZERO
var random_velocity := Vector2.ZERO
var random_degrees := 0

var retrieve_tweener : Tween
var fade_tweener : Tween
@onready var parent : Node2D = get_parent()

func _physics_process(delta: float) -> void:
	var super_parent : Node2D = get_node("../../../")
	if indeterminate:
		return
	look_at(super_parent.global_position)
	if !is_sticked:
		self.global_position = sticked_position + position_offset

func leave() -> void:
	sticked_position = self.global_position
	set_deferred("is_sticked", false)
	if retrieve_tweener:
		retrieve_tweener.kill()
	retrieve_tweener = create_tween().set_parallel()
	retrieve_tweener.tween_property(self, "scale", Vector2(1.5, 1.5), 0.25).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	#random_velocity.x = randi_range(-64, 64)
	#random_velocity.y = randi_range(-64, 64)

func retrieve() -> void:
	if retrieve_tweener:
		retrieve_tweener.kill()
	retrieve_tweener = create_tween().set_parallel()
	retrieve_tweener.tween_property(self, "position", Vector2.ZERO, 0.5).set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_BACK)
	retrieve_tweener.tween_property(self, "rotation_degrees", [360, -360].pick_random(), 0.5).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD).as_relative()
	retrieve_tweener.tween_property(self, "scale", Vector2(0.65, 0.65), 0.5).set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_BACK)
	await retrieve_tweener.finished
	is_sticked = true

func fade_away() -> void:
	indeterminate = true
	if fade_tweener:
		fade_tweener.kill()
	fade_tweener = create_tween().set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD).set_parallel()
	fade_tweener.tween_property(self, "position:x", -300, 1.5).as_relative()
	fade_tweener.tween_property(self, "rotation_degrees", -720, 1.5).as_relative()
	fade_tweener.tween_property(self, "modulate:a", 0, 1.5)
