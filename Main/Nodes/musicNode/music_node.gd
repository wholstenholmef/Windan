class_name musicNode
extends Node

var current_stream_01 : AudioStreamPlayer 
var current_stream_02 : AudioStreamPlayer
var subtrack_stream : AudioStreamPlayer = null
@export var default_sound_level : float = 0.35

@onready var windy_zone_stream_1 : AudioStreamPlayer = $aWindyZone/Stream1
@onready var windy_zone_stream_2 : AudioStreamPlayer = $aWindyZone/Stream2
@onready var into_wind_stream_1 : AudioStreamPlayer = $intoWind/Stream1
@onready var into_wind_stream_2 : AudioStreamPlayer = $intoWind/Stream2
@onready var slow_down_yesterday_stream_1 : AudioStreamPlayer = $slowDownYesterday/Stream1
@onready var slow_down_yesterday_stream_2 : AudioStreamPlayer = $slowDownYesterday/Stream2
@onready var never_gloopy_stream_1 : AudioStreamPlayer = $neverGloopy/Stream1
@onready var never_gloopy_stream_2 : AudioStreamPlayer = $neverGloopy/Stream2
@onready var secret_room_track : AudioStreamPlayer = $secretRoomTrack

#var into_wind : Resource = preload("res://Assets/OST/intoWind/into_wind_main.mp3")
#var into_wind_flute : Resource = preload("res://Assets/OST/intoWind/into_wind_flute.mp3")
#
#var slow_down_yesterday : Resource = preload("res://Assets/OST/SlowDownYesterday/MainSlowDownYesterday.mp3")
#var slow_down_yesterday_flute : Resource = preload("res://Assets/OST/SlowDownYesterday/WindsSlowDownYesterday.mp3")

var volume_tween : Tween 

func _ready() -> void:
	var songs_array : Array[AudioStreamPlayer] = [into_wind_stream_1, into_wind_stream_2, slow_down_yesterday_stream_1, slow_down_yesterday_stream_2, never_gloopy_stream_1, never_gloopy_stream_2]
	for audio_stream in songs_array:
		audio_stream.play()
		audio_stream.stop()

func play_track(id := 0) -> void:
	#await get_tree().process_frame
	if current_stream_01:
		current_stream_01.stop()
	if current_stream_02:
		current_stream_02.stop()
	#await get_tree().process_frame
	match id:
		-1:
			current_stream_01 = secret_room_track
		0:
			current_stream_01 = into_wind_stream_1
			current_stream_02 = into_wind_stream_2
		1:
			current_stream_01 = slow_down_yesterday_stream_1
			current_stream_02 = slow_down_yesterday_stream_2
		2:
			current_stream_01 = never_gloopy_stream_1
			current_stream_02 = never_gloopy_stream_2
		3: 
			current_stream_01 = windy_zone_stream_1
			current_stream_02 = null
	#await get_tree().process_frame
	current_stream_01.volume_db = linear_to_db(default_sound_level)
	if current_stream_01:
		current_stream_01.play()
	if current_stream_02:
		current_stream_02.play()
	#if current_stream_01:
		#current_stream_01.play()
	#if current_stream_02:
		#current_stream_02.play()

func play_subtrack(id := 0) -> void:
	match id:
		0: #House leitmotif
			subtrack_stream = windy_zone_stream_2
	if subtrack_stream: 
		subtrack_stream.play()
	if volume_tween:
		volume_tween.kill()
	volume_tween = create_tween().set_parallel()
	volume_tween.tween_property(current_stream_01, "volume_db", -60, 0.7)
	volume_tween.tween_property(current_stream_02, "volume_db", -60, 0.7)
	volume_tween.tween_property(subtrack_stream, "volume_db", linear_to_db(default_sound_level), 0.7)
	#volume_tween.tween_property(current_stream_01, "volume_db", linear_to_db(default_sound_level), 0.7)

func stop_subtrack() -> void:
	if !subtrack_stream:
		return
	if volume_tween:
		volume_tween.kill()
	volume_tween = create_tween().set_parallel()
	volume_tween.tween_property(current_stream_01, "volume_db", linear_to_db(default_sound_level), 0.5)
	volume_tween.tween_property(subtrack_stream, "volume_db", -60, 0.7)
	subtrack_stream = null
	#volume_tween.tween_property(current_stream_01, "volume_db", linear_to_db(default_sound_level), 0.7)
	
func activate_flute() -> void:
	if !current_stream_02:
		return
	if subtrack_stream:
		return
	if volume_tween:
		volume_tween.kill()
	volume_tween = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	volume_tween.tween_property(current_stream_02, "volume_db", linear_to_db(default_sound_level), 0.7)

func deactivate_flute() -> void:
	if !current_stream_02:
		return
	if volume_tween:
		volume_tween.kill()
	volume_tween = create_tween()
	volume_tween.tween_property(current_stream_02, "volume_db", -60, 2.5)

func smooth_mute() -> void:
	var new_volume_tween : Tween = create_tween().set_parallel()
	new_volume_tween.tween_property(current_stream_01, "volume_db", -60, 5)
	new_volume_tween.tween_property(current_stream_02, "volume_db", -60, 5)
