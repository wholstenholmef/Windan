class_name Player
extends CharacterBody2D

@export var default_speed : int = 300
@export var default_flying_speed : int = 10
@export var jump_power : int = 1200
@export var default_max_speed := Vector2(500, 500)
@export var indeterminate := true
var speed : int
var flying_speed : int
var max_speed : Vector2
var gravity :int = -4000

var state : int
enum MACHINE {
	RESTING,
	IDLE,
	WALKING, 
	JUMPING,
	FLYING,
	FALLING,
	LANDING,
	BLOWING,
	DEAD,
	FADING
}

var floor_normal := Vector2.ONE
var facing_direction := Vector2.RIGHT
var flying_direction := Vector2.RIGHT
var is_turning := false
var is_blowing := false
var blowing_intensity := 0.0
var can_fly := false
var is_in_turbo := false
var has_turned := false
var body_direction := Vector2.ZERO
var current_cip_index : int = 0
var is_in_jump_delay := false

var rotation_tweener : Tween
var flying_bar_tweener : Tween 
var cip_crown_tweener : Tween
var spur_tweener : Tween 
var camera_tweener : Tween
var touchscreen_controls_tweener : Tween

var carried_notes := false
var coyote_jump := false
var spinning := false
var jump_input_buffer := false
var queue_fading := false

var impulse_force := Vector2.ZERO
var max_falling_velocity := 1500

var current_cip_fade_index := 6
#Note variables
var note_offset := Vector2(-64, 0)
var collected_music_notes : Array[musicNote] = []
var braam_sfx_multiplier := 1.0

#Node references
@onready var transition_layer : transitionLayer        = %transitionLayer
@onready var vfx_node : Node2D                         = %VFX
@onready var animation_player : AnimationPlayer        = %animationPlayer
@onready var body_animation_player : AnimationPlayer   = %bodyAnimationPlayer
@onready var main_camera : mainCamera                  
@onready var sprite_2D : Sprite2D                      = %Sprite2D
@onready var body_sprite_2D : Sprite2D                 = %bodySprite2D
@onready var ghost_control : GhostControl              = %ghostControl
@onready var cips_crown_node : cipCrown                = %cipCrown
@onready var flying_collision_shape : CollisionShape2D = %flyingCollisionShape2D
@onready var pivot : Marker2D                          = %Pivot
@onready var floor_raycast : RayCast2D                 = %floorRaycast
@onready var wind_area : windArea                      = %windArea
var wind_collision_shape : CollisionShape2D
@onready var floor_particles_raycast : RayCast2D       = %floorParticlesRaycast
#Timers
@onready var flying_timer : Timer = %flyingTimer
@onready var turn_timer : Timer = %turnTimer
@onready var jump_input_buffer_timer : Timer = %jumpInputBuffer
@onready var coyote_time_timer : Timer = %coyoteTimeJump
@onready var jump_to_fly_delay_timer : Timer = %jumpToFlyDelay
@onready var cip_timer : Timer = %cipTimer
@onready var turbo_timer : Timer = %turboTimer
@onready var fading_timer : Timer = %fadingTimer
@onready var braam_multiplier_delay : Timer = %braamMultiplierDelay
#VFX
@onready var sand_particle : AnimatedSprite2D = %sandParticle
#SFX
@onready var propulsion_sfx : AudioStreamPlayer2D = %propulsionSFX
@onready var wind_blowing_sfx : AudioStreamPlayer2D = %windBlowingSFX
@onready var turbo_sfx : AudioStreamPlayer2D = %turboSFX
@onready var leaf_sfx : AudioStreamPlayer2D = %leafSFX
@onready var braam_sfx : AudioStreamPlayer2D = %braamSFX
#Spurs
@onready var upper_trail_2D : Trail2D = %upperTrail2D
@onready var down_trail_2D : Trail2D = %downTrail2D
#HUD
@onready var flying_progress_bar : ProgressBar = %flyingBar
@onready var touchscreen_controls_margin : MarginContainer = %touchscreenControlsMargin
#Debug
@onready var state_label : Label = %stateLabel
@onready var is_turning_label : Label = %isTurningLabel
@onready var can_jump_label : Label = %canJumpLabel
@onready var velocity_label : Label = %velocityLabel
@onready var coyote_label : Label = %coyoteLabel
@onready var jump_buffer_label : Label = %JumpBufferLabel
@onready var fps_label : Label = %FPSCounter

func _ready() -> void:
	vfx_node.top_level = true
	sand_particle.hide()
	set_indeterminate(indeterminate)
	wind_collision_shape = wind_area.get_node("windCollisionShape")
	speed = default_speed
	main_camera = get_viewport().get_camera_2d()
	max_speed = default_max_speed
	flying_speed = default_flying_speed
	wind_collision_shape.set_deferred("disabled", true)
	upper_trail_2D.set_active(false)
	down_trail_2D.set_active(false)
	body_sprite_2D.hide()
	touchscreen_controls_margin.modulate.a = 0

func set_indeterminate(state : bool) -> void:
	if state == true:
		state = MACHINE.RESTING
		indeterminate = true
		animation_player.play("acceptance")
		await animation_player.animation_finished
		animation_player.play("resting")
		cips_crown_node.modulate.a = 0
		
		if touchscreen_controls_tweener:
			touchscreen_controls_tweener.kill()
		touchscreen_controls_tweener = create_tween()
		touchscreen_controls_tweener.tween_property(touchscreen_controls_margin, "modulate:a", 0, 1)
	else:
		animation_player.play("Awakening")
		await animation_player.animation_finished
		indeterminate = false
		state = MACHINE.IDLE
		
		cips_crown_node.scale = Vector2.ZERO
		if cip_crown_tweener:
			cip_crown_tweener.kill()
		cip_crown_tweener = create_tween().set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_BACK).set_parallel()
		cip_crown_tweener.tween_property(cips_crown_node, "modulate:a", 1, 1)
		cip_crown_tweener.tween_property(cips_crown_node, "scale", Vector2.ONE, 1)
		
		if touchscreen_controls_tweener:
			touchscreen_controls_tweener.kill()
		touchscreen_controls_tweener = create_tween()
		touchscreen_controls_tweener.tween_property(touchscreen_controls_margin, "modulate:a", 1, 1)

#func set_fading(state := false) -> void:
	#if state == true:
		#state = MACHINE.FADING

func debug() -> void:
	state_label.text = "STATE: " + MACHINE.keys()[state]
	is_turning_label.text = "TURNING: " + str(is_turning)
	can_jump_label.text = "CAN_FLY: " + str(can_fly)
	velocity_label.text = "VELOCITY: " + str(velocity)
	coyote_label.text = "COYOTE: " + str(coyote_jump)
	jump_buffer_label.text = "JUMP_BUFFER: "+ str(jump_input_buffer)
	fps_label.text = "FPS:" + str(Engine.get_frames_per_second())

func _physics_process(delta: float) -> void:
	#debug()
	vfx_node.global_position = self.global_position
	if indeterminate:
		velocity = Vector2.ZERO
		return
	
	if queue_fading:
		fading_timer.start()
		cips_crown_node.acceleration_multiplier = 1
		state = MACHINE.FADING
		queue_fading = false
	
	impulse_force = lerp(impulse_force, Vector2.ZERO, delta * 7)
	max_falling_velocity = lerp(max_falling_velocity, 1500, delta * 5)
	velocity += flying_direction + impulse_force
	apply_floor_snap()
	move_and_slide()
	velocity.y = clamp(velocity.y, -3500, max_falling_velocity)
	
	for note_index in collected_music_notes.size():
		var selected_note : musicNote = collected_music_notes[note_index]
		if note_index == 0:
			selected_note.position = lerp(selected_note.global_position, self.global_position+(note_offset * facing_direction.x), delta * 5)
		else:
			selected_note.position = lerp(selected_note.global_position, collected_music_notes[note_index-1].global_position+(note_offset* facing_direction.x), delta * 5)
		
	floor_normal = self.get_floor_normal()
	if floor_normal:
		var floor_angle : float = clamp(floor_normal.angle_to(Vector2.UP), deg_to_rad(-50), deg_to_rad(50)) 
		sprite_2D.rotation = lerp_angle(sprite_2D.rotation, -floor_angle, delta * 5)
		body_sprite_2D.rotation = lerp_angle(body_sprite_2D.rotation, -floor_angle, delta * 5)
		#sprite_2D.rotation = -floor_angle
		#sprite_2D.rotation = clamp(rotation_degrees, -15, 15)
	else:
		sprite_2D.rotation = lerp_angle(sprite_2D.rotation, 0, delta * 5)
		body_sprite_2D.rotation = lerp_angle(body_sprite_2D.rotation, 0, delta * 5)
	
	if Input.is_action_just_pressed("salto"):
		jump_input_buffer = true
		jump_input_buffer_timer.start()
	
	match state:
		MACHINE.FADING:
			#speed = default_speed / 3
			velocity.y -= gravity * delta
			handle_movement()
			if velocity.x != 0:
				animation_player.play("fading_walking")
			else:
				animation_player.play("fading_idle")
		MACHINE.RESTING:
			pass
		
		MACHINE.IDLE:
			velocity.y -= gravity * delta
			handle_blowing()
			if floor_raycast.is_colliding():
				animation_player.play("idle")
			else:
				animation_player.play("idle_edge")
			animation_player.speed_scale = 1.0
			flying_direction = Vector2.ZERO
			can_fly = false
			handle_movement()
			handle_jumping()
			
			if velocity.x != 0:
				state = MACHINE.WALKING
			if !is_on_floor():
				state = MACHINE.FALLING

		MACHINE.WALKING:
			velocity.y -= gravity * delta
			handle_blowing()
			can_fly = false
			
			if velocity.x != 0:
				if animation_player.current_animation != "walking" and !is_turning:
					animation_player.play("walking")
			else:
				if animation_player.current_animation != "walking_against_a_wall":
					animation_player.play("walking_against_a_wall")
			
			handle_movement()
			handle_jumping()
			if velocity.x == 0:
				state = MACHINE.IDLE
			if !is_on_floor():
				coyote_jump = true
				coyote_time_timer.start()
				state = MACHINE.FALLING
		
		MACHINE.BLOWING:
			velocity = Vector2.ZERO
			if is_blowing:
				if animation_player.current_animation != "blowing":
					animation_player.play("start_blowing")
				
				blowing_intensity += delta / 2
				animation_player.speed_scale = blowing_intensity
				wind_blowing_sfx.pitch_scale = blowing_intensity + 0.5
				blowing_intensity = clamp(blowing_intensity, 0.5, 2.5)
				
			else:
				blowing_intensity = 0
				if animation_player.current_animation != "stop_blowing":
					animation_player.play("stop_blowing")
				wind_blowing_sfx.stop()
			body_sprite_2D.flip_h = (facing_direction == Vector2.LEFT)
			handle_blowing()
	
		MACHINE.JUMPING:
			velocity.x = 0
			velocity.y -= gravity * delta
			#handle_movement()
			
			if !is_on_floor():
				handle_movement()
				if velocity.y > 0:
					state = MACHINE.FALLING
			else:
				if !is_in_jump_delay:
					state = MACHINE.IDLE
		
		MACHINE.FALLING:
			velocity.y -= gravity * delta
			handle_movement()
			handle_jumping()
			
			if spinning:
				if animation_player.current_animation != "spin":
					animation_player.play("spin")
			else:
				if animation_player.current_animation != "falling":
					animation_player.play("falling")
			
			if is_on_floor():
				#Landing logic
				retrieve_cips()
				state = MACHINE.LANDING
				spinning = false
				wind_collision_shape.set_deferred("disabled", true)
		
		MACHINE.LANDING:
			velocity.x = 0
			handle_jumping()
			animation_player.speed_scale = 1
			if animation_player.current_animation != "landing":
				animation_player.play("landing")
	
		MACHINE.FLYING:
			sprite_2D.flip_h = false
			#if animation_player.current_animation != "flying":
				#animation_player.play("flying")
			handle_flying_movement()
			#if is_on_floor():
				#retrieve_cips()
				#stop_flying()
				#state = MACHINE.LANDING

func handle_movement() -> void:
	print(velocity.x)
	velocity.x = 0
	if Input.is_action_pressed("derecha"):
		velocity.x += speed
		sprite_2D.flip_h = false
		pivot.scale.x = 1
		#Turning logic
		if facing_direction == Vector2.LEFT:
			turn_timer.start()
			is_turning = true
			if animation_player.current_animation != "turn":
				animation_player.play("turn")
			facing_direction = Vector2.RIGHT
	if Input.is_action_pressed("izquierda"):
		velocity.x -= speed
		sprite_2D.flip_h = true
		pivot.scale.x = -1
		#Turning logic
		if facing_direction == Vector2.RIGHT:
			turn_timer.start()
			is_turning = true
			if animation_player.current_animation != "turn":
				animation_player.play("turn")
			facing_direction = Vector2.LEFT
	
func handle_jumping() -> void:
	if is_on_floor():
		if Input.is_action_just_pressed("salto") or jump_input_buffer:
			is_in_jump_delay = true
			jump_input_buffer = false
			state = MACHINE.JUMPING
			animation_player.play("Jump")
	else:
		if can_fly and (Input.is_action_just_pressed("salto") or jump_input_buffer):
			start_flying()

	if coyote_jump:
		if Input.is_action_just_pressed("salto"):
			spinning = true
			state = MACHINE.JUMPING
			jump()
			#%animationPlayer.play("Jump")
			#%animationPlayer.seek(0.14)

func jump(multiplier : float = 1) -> void:
	velocity.y = -jump_power * multiplier
	jump_to_fly_delay_timer.start()
	is_in_jump_delay = false

func handle_blowing() -> void:
	if Input.is_action_just_pressed("soplar"):
		is_blowing = true
		state = MACHINE.BLOWING
		globalMusicNode.activate_flute()
	if Input.is_action_just_released("soplar"):
		is_blowing = false
		body_sprite_2D.hide()
		wind_collision_shape.set_deferred("disabled", true)
		globalMusicNode.deactivate_flute()
		#animation_player.play("stop_blowing")
		#state = MACHINE.IDLE

func handle_flying_movement() -> void:
	floor_particles_raycast.global_rotation = 0
	if floor_particles_raycast.is_colliding():
		sand_particle.show()
		sand_particle.scale.x = 2.5 * facing_direction.x
		sand_particle.global_position.y = floor_particles_raycast.get_collision_point().y
	else:
		sand_particle.hide()
	
	
	#Flying input
	body_sprite_2D.show()
	flying_direction = Input.get_vector("izquierda", "derecha", "arriba", "abajo")
	velocity += flying_direction * flying_speed
	velocity.x = clamp(velocity.x, -max_speed.x, max_speed.x)
	velocity.y = clamp(velocity.y, -max_speed.y, max_speed.y)
	
	#if Input.is_action_just_pressed("derecha"):
		#sand_particle.scale.x  = 2.5
	#if Input.is_action_just_pressed("izquierda"):
		#sand_particle.scale.x = -2.5
	
	#Turning logic
	if Input.is_action_pressed("izquierda"):
		facing_direction = Vector2.LEFT
		if velocity.x > 0:
			velocity += flying_direction * (flying_speed*2.5)
	if Input.is_action_pressed("derecha"):
		facing_direction = Vector2.RIGHT
		if velocity.x < 0:
			velocity += flying_direction * (flying_speed*2.5)
	
	if Input.is_action_pressed("arriba"):
		if !has_turned:
			has_turned = true
			body_animation_player.play("turn_up")
			body_direction = Vector2.UP
		if velocity.y > 0:
			velocity += flying_direction * (flying_speed*2.5)
	if Input.is_action_pressed("abajo"):
		if !has_turned:
			has_turned = true
			body_animation_player.play("turn_down")
			body_direction = Vector2.DOWN
		if velocity.y < 0:
			velocity += flying_direction * (flying_speed*2.5)
	
	if Input.is_action_just_released("arriba") or Input.is_action_just_released("abajo"):
		has_turned = false
		if body_direction == Vector2.UP:
			body_animation_player.play_backwards("turn_up")
		elif body_direction == Vector2.DOWN:
			body_animation_player.play_backwards("turn_down")
	
	if is_on_wall() or is_on_ceiling():
		animation_player.speed_scale = 1
		if animation_player.current_animation != "flying_against_a_wall":
			animation_player.play("flying_against_a_wall")
	else:
		if animation_player.current_animation != "flying":
			animation_player.play("flying")
		animation_player.speed_scale = (velocity.length() / 900)
		#Face forwards the flying direction
		self.rotation = velocity.angle()
		sprite_2D.flip_v = velocity.x < 0

	#if flying_bar_tweener:
		#flying_bar_tweener.kill()
	#flying_bar_tweener = create_tween()
	#flying_bar_tweener.tween_property(flying_progress_bar, "modulate:a", 1, 0.5)
	
	#Propulsion SFX
	propulsion_sfx.pitch_scale = (velocity.length() / 250) + 0.25
	#print(velocity.length())
	
	#Stop flying
	if Input.is_action_just_pressed("salto"):
		stop_flying()

func start_flying() -> void:
	state = MACHINE.FLYING
	flying_direction.y = Vector2.UP.y * 20
	flying_direction.x = facing_direction.x * (flying_speed*10)
	floor_particles_raycast.set_deferred("enabled", true)
	
	flying_collision_shape.set_deferred("disabled", false)
	wind_collision_shape.set_deferred("disabled", false)
	floor_raycast.set_deferred("enabled", false)
	globalMusicNode.activate_flute()
	pivot.scale.x = -1
	body_sprite_2D.flip_h = false
	jump_input_buffer = false
	flying_timer.start()
	cip_timer.start()
	propulsion_sfx.play()
	main_camera.tween_zoom(0.75)
	upper_trail_2D.set_active(true)
	down_trail_2D.set_active(true)

func stop_flying() -> void:
	state = MACHINE.FALLING
	floor_particles_raycast.set_deferred("enabled", false)
	sand_particle.hide()
	wind_collision_shape.set_deferred("disabled", true)
	flying_collision_shape.set_deferred("disabled", true)
	floor_raycast.set_deferred("enabled", true)
	globalMusicNode.deactivate_flute()
	body_animation_player.stop()
	body_sprite_2D.hide()
	sprite_2D.flip_v = false
	can_fly = false
	cip_timer.stop()
	flying_timer.stop()
	propulsion_sfx.stop()
	spinning = true
	
	upper_trail_2D.set_active(false)
	down_trail_2D.set_active(false)
	
	main_camera.tween_zoom(1.0, 2.5)
	
	#Rotate to floor rotation
	if rotation_tweener:
		rotation_tweener.kill()
	rotation_tweener = create_tween()
	rotation_tweener.tween_property(self, "rotation_degrees", 0, 0.5).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)

func turbo() -> void:
	retrieve_cips()
	flying_timer.start()
	turbo_timer.start()
	ghost_control.set_active(true)
	
	flying_speed = 20
	max_speed = Vector2(1000, 1000)
	main_camera.tween_zoom(0.55, 0.55)
	velocity.x *= 2.5
	velocity.y *= 2.5
	
	#Turbo SFX
	turbo_sfx.play()
	turbo_sfx.pitch_scale = randf_range(0.9, 1.1)

func shoot_turbo(shoot_angle : float, multiplier : float = 1.0) -> void:
	ghost_control.set_active(true)
	max_falling_velocity = 2000
	stop_flying()
	var shoot_vector : Vector2 = Vector2.from_angle(shoot_angle)
	velocity.y = shoot_vector.y * (2000 * multiplier) 
	impulse_force.x = shoot_vector.x * (3500 * multiplier)
	braam_multiplier_delay.start()
	braam_sfx.play()
	braam_sfx.pitch_scale = braam_sfx_multiplier
	braam_sfx_multiplier += 0.15
	#velocity.x = shoot_vector.x * (5000 * multiplier)
	#print(shoot_vector)
	#velocity = (-shoot_vector * (1000 * multiplier))
	#velocity.x *= (2.5 * multiplier)
	#velocity.y *= (2.5 * multiplier)

func _on_jump_to_fly_delay_timeout() -> void:
	if !is_on_floor():
		can_fly = true

func _on_cip_timer_timeout() -> void:
	if current_cip_index > cips_crown_node.get_child_count()-1:
		return
	var cip_marker : Node2D = cips_crown_node.get_child(current_cip_index)
	var marker_child : Cip = cip_marker.get_child(0)
	marker_child.leave()
	
	var pitch : float = float(current_cip_index) / 5.0
	#pitch = clamp(pitch, 0.5, 3)
	leaf_sfx.play()
	leaf_sfx.pitch_scale = 0.8 + pitch
	marker_child.scale = Vector2.ONE
	current_cip_index += 1

func retrieve_cips() -> void:
	#Reset progress bar
	if flying_bar_tweener:
		flying_bar_tweener.kill()
	flying_bar_tweener = create_tween()
	flying_bar_tweener.tween_property(flying_progress_bar, "value", flying_progress_bar.max_value, 0.4).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	flying_bar_tweener.tween_property(flying_progress_bar, "modulate:a", 0, 1)
	
	for cip in cips_crown_node.get_children():
		var marker_cip : Cip = cip.get_child(0)
		marker_cip.retrieve()
		await get_tree().create_timer(0.1).timeout
	current_cip_index = 0

func _on_flying_timer_timeout() -> void:
	stop_flying()

func _on_area_2D_area_entered(area: Area2D) -> void:
	if area is cameraMarker:
		var camera_marker : cameraMarker = area
		if main_camera.override_player_targeting:
			main_camera.retarget(camera_marker)
	
	if state == MACHINE.FLYING:
		if area is TurboRing:
			turbo()
			var ring : TurboRing = area
			ring.player_passed()
	if area is ShootRing:
		var shoot_ring : ShootRing = area
		self.global_position = shoot_ring.global_position
		shoot_turbo(shoot_ring.global_rotation, shoot_ring.shoot_multiplier)
		shoot_ring.player_passed()
	
	if area is deathArea:
		if state == MACHINE.DEAD:
			return
		death()
	
	if area is musicNote:
		var music_note : musicNote = area
		if !music_note.collected:
			music_note.collected = true
			music_note.get_node("CollisionShape2D").set_deferred("disabled", true)
			music_note.get_node("CameraMarker").queue_free()
			collected_music_notes.append(music_note)
		music_note.play_sound()
		
		#zampona_sfx.pitch_scale = 1 + (collected_music_notes.size() * 0.25)
		#zampona_sfx.play()

func death() -> void:
	velocity = Vector2.ZERO
	state = MACHINE.DEAD
	animation_player.play("death")
	await get_tree().create_timer(1).timeout
	transition_layer.fade_in()
	await transition_layer.transition_finished
	transition_layer.fade_out()
	global_position = get_closest_checkpoint_marker()
	set_indeterminate(false)

func get_closest_checkpoint_marker() -> Vector2:
	var checkpoints_array : Array = get_tree().get_nodes_in_group("checkpointMarker")
	if checkpoints_array.is_empty():
		return Vector2.ZERO
	var closest_marker : Marker2D = null
	var closest_distance : float = 0.0
	for marker : Marker2D in checkpoints_array:
		var current_marker_distance : float = self.position.distance_to(marker.global_position)
		if closest_marker == null or current_marker_distance < closest_distance:
			closest_marker = marker
			closest_distance = current_marker_distance
	return closest_marker.global_position

func _on_area_2d_area_exited(area: Area2D) -> void:
	if area is cameraMarker:
		main_camera.retarget(self)

func _on_turbo_timer_timeout() -> void:
	ghost_control.set_active(false)
	flying_speed = default_flying_speed
	max_speed = default_max_speed
	#main_camera.tween_zoom(0.75, 0.75)

func _on_coyote_time_jump_timeout() -> void:
	coyote_jump = false

func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	match anim_name:
		"turn":
			is_turning = false
			animation_player.play("walking")
		"start_flying":
			animation_player.play("flying")
			upper_trail_2D.set_active(true)
			down_trail_2D.set_active(true)
		"landing":
			state = MACHINE.IDLE
			animation_player.play("idle")
		"start_blowing":
			body_sprite_2D.show()
			animation_player.play("blowing")
			wind_blowing_sfx.play()
			wind_collision_shape.set_deferred("disabled", false)
		"stop_blowing":
			state = MACHINE.IDLE
			wind_blowing_sfx.stop()
		"Awakening":
			state = MACHINE.FALLING

func _on_jump_input_buffer_timeout() -> void:
	jump_input_buffer = false

func _on_turn_timer_timeout() -> void:
	is_turning = false

func _on_fading_timer_timeout() -> void:
	speed -= 15
	speed = clamp(speed,250, 300)
	
	current_cip_fade_index -= 1
	if current_cip_fade_index <= 0:
		fading_timer.stop()
	if current_cip_fade_index == 3:
		current_cip_fade_index = 2
	var current_cip_instance : Node2D = cips_crown_node.get_node_or_null("CipMarker" + str(current_cip_fade_index))
	if !current_cip_instance:
		return
	var cip : Cip = current_cip_instance.get_node_or_null("Cip")
	if !cip:
		return
	cip.fade_away()

func _on_braam_multiplier_delay_timeout() -> void:
	braam_sfx_multiplier = 1.0
