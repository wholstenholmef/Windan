extends Node2D

@onready var frame_door_sprite : Sprite2D = %frameDoor
var current_note : musicNote
#var own_music_note : musicNote
var music_note_tweener : Tween

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body is not Player:
		return
	if current_note:
		return
	var player_node : Player = body
	if player_node.collected_music_notes.is_empty():
		return
	
	var first_note : musicNote = player_node.collected_music_notes[0]
	player_node.collected_music_notes.erase(first_note)
	current_note = first_note
	if music_note_tweener:
		music_note_tweener.kill()
	music_note_tweener = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	music_note_tweener.tween_property(current_note, "position", self.global_position, 0.7)
	music_note_tweener.tween_property(frame_door_sprite, "position:y", 370, 0.5)
	await music_note_tweener.finished
	current_note.get_node("CollisionShape2D").set_deferred("disabled", false)
	self.process_mode = Node.PROCESS_MODE_DISABLED

#func _physics_process(delta: float) -> void:
	#if !own_music_note:
		#
	#pass
	#first_note.position = lerp(first_note.position, self.global_position, delta * 2)
