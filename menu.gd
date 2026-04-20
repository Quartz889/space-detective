extends Control

@onready var anim = $AnimationPlayer
@onready var anim2 = $AnimationPlayer2

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	anim.play("bg")
	anim2.play("fade_in")


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_button_2_button_down() -> void:
	get_tree().quit()


func _on_button_button_down() -> void:
	get_tree().change_scene_to_file("res://Cutscene.tscn")
