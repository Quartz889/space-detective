extends Node2D

@onready var anim = $AnimationPlayer
@onready var label = $Label

func _ready() -> void:
	anim.play("scroll")
	label.text = "You scored " + str(Globals.score) + "/13 points"

func _process(delta: float) -> void:
	pass

func go_back():
	get_tree().change_scene_to_file("res://menu.tscn")
