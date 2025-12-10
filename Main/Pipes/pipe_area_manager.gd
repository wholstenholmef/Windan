class_name pipeAreaManager
extends Area2D

@onready var pipeNode : Node2D = %pipeNode
var pipes := []

func _ready() -> void:
	pipes = pipeNode.get_children()

func _on_body_entered(body: Node2D) -> void:
	if body is not Player:
		return
	for pipe : pipeBase in pipes:
		pipe.reveal_pipe()

func _on_body_exited(body: Node2D) -> void:
	if body is not Player:
		return
	for pipe : pipeBase in pipes:
		pipe.hide_pipe()
