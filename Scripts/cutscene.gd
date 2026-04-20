extends Node2D

@onready var anim_player = $AnimationPlayer

func _ready():
	anim_player.play("Intro")
	
func switch_scene_to_game():
	get_tree().change_scene_to_file("res://main.tscn")
