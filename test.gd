extends Control

@export_group("Clue Viewer")
@export var clues: Array[ClueData] = []
var index = 0

@onready var field = $Panel2/RichTextLabel
@onready var texture = $Panel2/Sprite2D

@export_group("Questionnaire")
@export var correct_answers : Array[String] = ["Note", "The Guard", "Strange Device", "Lab A"]
@onready var question_container = $Panel/VBoxContainer

func _ready() -> void:
	if clues.size() > 0:
		check_field()

func check_field():
	if clues.size() > index:
		field.text = clues[index].clue_text
		if clues[index].clue_image:
			texture.texture = clues[index].clue_image
		else:
			texture.texture = null

func _on_up_button_down() -> void:
	if index > 0:
		index -= 1
		check_field()

func _on_down_button_down() -> void:
	if index < clues.size() - 1:
		index += 1
		check_field()

func _on_submit_pressed():
	validate_answers()

func _on_button_button_down() -> void:
	validate_answers()

func validate_answers():
	var correct_count = 0
	var current_answer_idx = 0
	
	for row in question_container.get_children():
		if row is HBoxContainer:
			var dropdown = find_dropdown_in_row(row)
			
			if dropdown:
				var selected_idx = dropdown.get_selected_id()
				var player_guess = dropdown.get_item_text(selected_idx)
				
				if current_answer_idx < correct_answers.size():
					if player_guess == correct_answers[current_answer_idx]:
						correct_count += 1
				current_answer_idx += 1
	
	display_results(correct_count, correct_answers.size())

func find_dropdown_in_row(row_node: Node) -> OptionButton:
	for child in row_node.get_children():
		if child is OptionButton:
			return child
	return null

@onready var anim = $AnimationPlayer

func display_results(score, total):
	Globals.score = score
	anim.play("fade_out")
	if score == total:
		print("Perfect score! You win.")
	else:
		print("You got ", score, " out of ", total, " right.")

func change_level():
	get_tree().change_scene_to_file("res://result.tscn")
