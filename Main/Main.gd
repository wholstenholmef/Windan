extends Node2D

@onready var player_node : Player = %Player
var main_camera : mainCamera

@onready var transition_layer : transitionLayer = %transitionLayer

@onready var level_1_node : Node2D = %level1
@onready var level_2_node : Node2D = %level2
@onready var level_3_node : Node2D = %level3
@onready var level_4_node : Node2D = %level4
@onready var secret_room  : Node2D  = %secretRoom

@onready var rock_paper_texture_canvas : CanvasLayer = %rockPaperTextureCanvas
@onready var sand_paper_texture_canvas : CanvasLayer = %sandPaperTextureCanvas
@onready var cloth_paper_texture_canvas : CanvasLayer = %clothPaperTextureCanvas

@onready var background_animation_player : AnimationPlayer = %backgroundAnimationPlayer
@onready var level_2_animation_player : AnimationPlayer = %level2AnimationPlayer
@onready var ending_animation_player : AnimationPlayer = %endingAnimationPlayer

@onready var poem_1 : Label = %Poem01
@onready var poem_2 : Label = %Poem02
@onready var poem_3 : Label = %Poem03
@onready var poem_4 : Label = %Poem04

var current_level_node : Node2D 
var current_paper_texture_canvas : CanvasLayer

var background_tweener : Tween 

@export var mute_master : bool = false
@export var mute_music : bool  = false
@export var mute_sfx : bool    = false

var poem_tweener : Tween 

func _ready() -> void:
	main_camera = get_viewport().get_camera_2d()
	
	AudioServer.set_bus_mute(0, mute_master)
	AudioServer.set_bus_mute(1, mute_sfx)
	AudioServer.set_bus_mute(3, mute_sfx)
	AudioServer.set_bus_mute(2, mute_music)
	
	for poem : Label in [poem_1, poem_2, poem_3, poem_4]:
		poem.visible_ratio = 0
	
	var level_array : Array[Node2D] = [level_1_node, level_2_node, level_3_node, level_4_node, secret_room]
	for level : Node2D in level_array:
		level.call_deferred("hide")
		level.set_deferred("process_mode", Node.PROCESS_MODE_DISABLED)
	secret_room.hide()
	secret_room.set_deferred("process_mode", Node.PROCESS_MODE_DISABLED)
	rock_paper_texture_canvas.hide()
	sand_paper_texture_canvas.hide()
	cloth_paper_texture_canvas.hide()

func _on_cave_bound_area_body_entered(body: Node2D) -> void:
	change_to_level_node(level_1_node)
	cave_transition()

func _on_desert_bound_area_body_entered(body: Node2D) -> void:
	if current_level_node == level_2_node:
		return
	change_to_level_node(level_2_node)
	desert_transition()

func _on_tower_bound_area_body_entered(body: Node2D) -> void:
	if current_level_node == level_3_node:
		return
	change_to_level_node(level_3_node)
	tower_transition()

func _on_prelude_hills_bound_area_body_entered(body: Node2D) -> void:
	if current_level_node == level_4_node:
		return
	change_to_level_node(level_4_node)
	prelude_transition()

func change_to_level_node(selected_level : Node2D) -> void:
	if current_level_node == selected_level:
		return
	await get_tree().process_frame
	hide_level_node(current_level_node)
	current_level_node = selected_level
	current_level_node.call_deferred("show")
	current_level_node.set_deferred("process_mode", Node.PROCESS_MODE_INHERIT)

func hide_level_node(selected_level : Node2D) -> void:
	if selected_level == null:
		return
	match selected_level:
	#level_1_node:
		#await get_tree().create_timer(1)
		level_2_node:
			level_2_animation_player.play("desert_detransition")
	selected_level.call_deferred("hide")
	selected_level.set_deferred("process_mode", Node.PROCESS_MODE_DISABLED)

func cave_transition() -> void:
	main_camera.set_deferred("limit_left", 0) 
	main_camera.set_deferred("limit_bottom", 1200) 
	change_paper_canvas(rock_paper_texture_canvas)
	if !player_node.indeterminate: 
		globalMusicNode.play_track(0)

func desert_transition() -> void:
	main_camera.set_deferred("limit_left", 8500) 
	main_camera.set_deferred("limit_bottom", -2000) 
	main_camera.set_deferred("limit_top", -10865)
	main_camera.set_deferred("limit_right",321300)
	change_paper_canvas(sand_paper_texture_canvas)
	globalMusicNode.play_track(1)
	level_2_animation_player.play("transition_to_desert")

func tower_transition() -> void:
	background_animation_player.play("transition_to_tower")
	main_camera.set_deferred("limit_left", 32170) 
	main_camera.set_deferred("limit_bottom", -4690) 
	main_camera.set_deferred("limit_top", -41850) 
	main_camera.set_deferred("limit_right",34380)
	main_camera.set_fixed_zoom(0.6)
	globalMusicNode.play_track(2)
	change_paper_canvas(cloth_paper_texture_canvas)

func _on_tower_entrace_bound_area_body_entered(body: Node2D) -> void:
	main_camera.set_deferred("limit_left", 32170) 
	main_camera.set_deferred("limit_bottom", -2000) 
	main_camera.set_deferred("limit_top", -4440)
	main_camera.set_deferred("limit_right", 34380)

func prelude_transition() -> void:
	player_node.queue_fading = true
	globalMusicNode.play_track(3)
	main_camera.override_player_targeting = true
	main_camera.set_deferred("limit_left", 29000) 
	main_camera.set_deferred("limit_right", 50000) 
	main_camera.set_deferred("limit_bottom", -41850) 
	main_camera.set_deferred("limit_top", -45000)
	main_camera.set_fixed_zoom(0.4)
	background_animation_player.play("transition_to_prelude")

func change_paper_canvas(new_paper_canvas : CanvasLayer) -> void:
	if new_paper_canvas == current_paper_texture_canvas:
		return
	
	var canvas_parallax : Parallax2D = new_paper_canvas.get_node_or_null("Parallax2D")
	if canvas_parallax == null:
		print("Canvas does not have an assigned parallax")
		return
	
	new_paper_canvas.show()
	if background_tweener:
		background_tweener.kill()
	background_tweener = create_tween().set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE).set_parallel()
	background_tweener.tween_property(canvas_parallax, "modulate:a", 1, 1)
	
	if current_paper_texture_canvas:
		var current_canvas_parallax : Parallax2D = current_paper_texture_canvas.get_node_or_null("Parallax2D")
		if current_canvas_parallax == null:
			print("Canvas does not have an assigned parallax")
			return
		background_tweener.tween_property(current_canvas_parallax, "modulate:a", 0, 1)
	
	#await background_tweener.finished
	if current_paper_texture_canvas:
		current_paper_texture_canvas.hide()
	current_paper_texture_canvas = new_paper_canvas

func _on_mute_area_body_entered(body: Node2D) -> void:
	globalMusicNode.smooth_mute()

func _on_poem_area_1_body_entered(body: Node2D) -> void:
	if body is not Player:
		return
	poem_1.modulate.a = 1
	if poem_tweener:
		poem_tweener.kill()
	poem_tweener = create_tween().set_parallel()
	poem_tweener.tween_property(poem_1, "visible_ratio", 1, 10)
	poem_tweener.tween_property(poem_2, "modulate:a", 0, 2)

func _on_poem_area_2_body_entered(body: Node2D) -> void:
	if body is not Player:
		return
	poem_2.modulate.a = 1
	if poem_tweener:
		poem_tweener.kill()
	poem_tweener = create_tween()
	poem_tweener.tween_property(poem_1, "modulate:a", 0, 1)
	poem_tweener.tween_property(poem_2, "visible_ratio", 1, 4)
	poem_tweener.tween_property(poem_3, "visible_ratio", 1, 4)

func _on_poem_area_3_body_entered(body: Node2D) -> void:
	if body is not Player:
		return
	poem_3.modulate.a = 1
	if poem_tweener:
		poem_tweener.kill()
	poem_tweener = create_tween()
	poem_tweener.tween_property(poem_2, "modulate:a", 0, 0.5)
	poem_tweener.tween_property(poem_3, "modulate:a", 0, 0.5)
	poem_tweener.tween_property(poem_4, "visible_ratio", 1, 5)

func _on_ending_area_body_entered(body: Node2D) -> void:
	player_node.set_indeterminate(true)
	main_camera.set_indeterminate(true)
	ending_animation_player.play("ending")

func _on_ending_animation_player_animation_finished(anim_name: StringName) -> void:
	transition_layer.fade_in()
	await transition_layer.transition_finished
	get_tree().reload_current_scene()

func _on_secret_room_bound_body_entered(body: Node2D) -> void:
	secret_room.call_deferred("show")
	secret_room.process_mode = Node.PROCESS_MODE_INHERIT
	globalMusicNode.play_track(-1)

func _on_secret_room_bound_body_exited(body: Node2D) -> void:
	secret_room.call_deferred("hide")
	secret_room.process_mode = Node.PROCESS_MODE_DISABLED
	globalMusicNode.play_track(1)
