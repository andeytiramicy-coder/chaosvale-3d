extends Node3D

var SYSTEMS = [
		[Node3D,              preload("res://environment.gd")],
		[Node3D,              preload("res://chunks.gd")],
		[CharacterBody3D,     preload("res://player.gd")],
		[Node3D,              preload("res://camera.gd")]
]
func _ready() -> void:
	for item in SYSTEMS:
		var node: Node = item[0].new()
		node.set_script(item[1])
		add_child(node)
