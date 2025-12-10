extends Node2D

@export var show_intro := true

var state : int
enum MACHINE{
	WAITING_INPUT,
	GAME_START,
	CREDITS
}
var cursor_tweener : Tween
var cursor_idx := 0
enum CURSOR_MACHINE{
	START,
	OPTIONS, 
	CREDITS
}

@onready var player_node : Player = %Player
var main_camera : mainCamera
@onready var animation_player : AnimationPlayer = %AnimationPlayer
@onready var cursor : Sprite2D = %cursorSprite
@onready var start_margin : MarginContainer = %startMargin
@onready var options_margin : MarginContainer = %optionsMargin
@onready var credits_margin : MarginContainer = %creditsMargin

@onready var credits_animation_player : AnimationPlayer = %creditsAnimationPlayer

#signal intro_finished

func _ready() -> void:
	main_camera = get_viewport().get_camera_2d()
	main_camera.reset_smoothing()
	if !show_intro:
		player_node.call_deferred("set_indeterminate", false)
		main_camera.call_deferred("set_indeterminate", false)
		self.queue_free()
	await get_tree().process_frame
	state = MACHINE.WAITING_INPUT
	move_cursor()

func _physics_process(delta: float) -> void:
	if state != MACHINE.WAITING_INPUT:
		return
	
	if Input.is_action_just_pressed("arriba"):
		cursor_idx -= 1
		move_cursor()
	if Input.is_action_just_pressed("abajo"):
		cursor_idx += 1
		move_cursor()
	if Input.is_action_just_pressed("ui_accept"):
		select_cursor()

func move_cursor() -> void:
	if cursor_idx < 0:
		cursor_idx = 2
	if cursor_idx > 2:
		cursor_idx = 0
	
	var target_position := Vector2.ZERO
	match cursor_idx:
		0:
			target_position = start_margin.global_position - Vector2(0, -32)
		1:
			target_position = options_margin.global_position - Vector2(0, -32)
		2:
			target_position = credits_margin.global_position - Vector2(0, -32)
	if cursor_tweener:
		cursor_tweener.kill()
	cursor_tweener = create_tween()
	cursor_tweener.tween_property(cursor, "position", target_position, 0.25).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)

func select_cursor() -> void:
	if state != MACHINE.WAITING_INPUT:
		return
	match cursor_idx:
		0:
			state = MACHINE.GAME_START
			animation_player.play("on_start_pressed")
			await animation_player.animation_finished
			animation_player.play("game_intro")
			await animation_player.animation_finished
			#intro_finished.emit()
			globalMusicNode.play_track(0)
			player_node.call_deferred("set_indeterminate", false)
			main_camera.call_deferred("set_indeterminate", false)
			self.queue_free()
		1:
			globalPauseLayer.open()
		2:
			state = MACHINE.CREDITS
			credits_animation_player.play("open_credits")
			await credits_animation_player.animation_finished
			state = MACHINE.WAITING_INPUT

func _on_play_button_pressed() -> void:
	if cursor_idx != 0:
		cursor_idx = 0
		move_cursor()
		return
	else:
		select_cursor()

func _on_options_button_pressed() -> void:
	if cursor_idx != 1:
		cursor_idx = 1
		move_cursor()
		return
	else:
		select_cursor()

func _on_credits_button_pressed() -> void:
	if cursor_idx != 2:
		cursor_idx = 2
		move_cursor()
		return
	else:
		select_cursor()
