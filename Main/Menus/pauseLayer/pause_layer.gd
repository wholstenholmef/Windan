class_name pauseLayer
extends CanvasLayer

var cursor_idx : int = 0

var is_open := false
var tweener : Tween

@onready var animation_player : AnimationPlayer = $AnimationPlayer

@onready var cursor_sprite : AnimatedSprite2D = %cursorSprite
@onready var master_volume_slider : HSlider   = %masterVolumeSlider
@onready var music_volume_control : HSlider   = %musicVolumeSlider
@onready var effects_volume_control : HSlider = %effectsVolumeControl
@onready var close_label : Label              = %closeLabel

func _physics_process(_delta: float) -> void:
	if Input.is_action_just_pressed("pause"):
		if is_open:
			close()
		else:
			open()
	
	if !is_open:
		return
	if Input.is_action_just_pressed("ui_down"):
		cursor_idx += 1
		if cursor_idx > 3:
			cursor_idx = 0
		move_cursor()
	if Input.is_action_just_pressed("ui_up"):
		cursor_idx -= 1
		if cursor_idx < 0:
			cursor_idx = 3
		move_cursor()
	if Input.is_action_just_pressed("ui_accept"):
		select_index()

func move_cursor() -> void:
	var target_position : Vector2
	match cursor_idx:
		0:
			target_position = master_volume_slider.global_position - Vector2(0, -32)
		1:
			target_position = music_volume_control.global_position - Vector2(0, -32)
		2:
			target_position = effects_volume_control.global_position - Vector2(0, -32)
		3:
			target_position = close_label.global_position - Vector2(0, -32)
	if tweener:
		tweener.kill()
	tweener = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tweener.tween_property(cursor_sprite, "global_position", target_position, 0.5)

func select_index() -> void:
	match cursor_idx:
		0:
			sum_volume_slider(master_volume_slider)
		1:
			sum_volume_slider(music_volume_control)
		2:
			sum_volume_slider(effects_volume_control)
		3:
			close()

func sum_volume_slider(selected_slider : HSlider) -> void:
	if selected_slider.value == 1:
		selected_slider.value = 0
	else:
		selected_slider.value += 0.25
	AudioServer.set_bus_volume_linear(cursor_idx, selected_slider.value)
	
func open() -> void:
	AudioServer.set_bus_effect_enabled(0, 0, true)
	get_tree().paused = true
	is_open = true
	self.show()
	animation_player.play("open_menu")
	await animation_player.animation_finished
	cursor_idx = 0
	move_cursor()
	animation_player.play("loop_menu")

func close() -> void:
	AudioServer.set_bus_effect_enabled(0, 0, false)
	is_open = false
	animation_player.play("close_menu")
	await animation_player.animation_finished
	get_tree().paused = false
	self.hide()

func _on_master_volume_button_pressed() -> void:
	if cursor_idx != 0:
		cursor_idx = 0
		move_cursor()
	else:
		select_index()

func _on_music_volume_button_pressed() -> void:
	if cursor_idx != 1:
		cursor_idx = 1
		move_cursor()
	else:
		select_index()

func _on_sfx_volume_button_pressed() -> void:
	if cursor_idx != 2:
		cursor_idx = 2
		move_cursor()
	else:
		select_index()

func _on_back_button_pressed() -> void:
	if cursor_idx != 3:
		cursor_idx = 3
		move_cursor()
	else:
		select_index()
