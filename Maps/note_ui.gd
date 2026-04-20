extends CanvasLayer

# Changed to RichTextLabel for better handling of long text and newlines
@onready var text_box = $RichTextLabel 
@onready var sprite_display = $TextureRect

var active_clue_node = null

func _ready():
	hide()
	process_mode = Node.PROCESS_MODE_ALWAYS 
	
	if not text_box: 
		print("Error: NoteUI missing RichTextLabel node!")
	
	if not sprite_display: 
		print("Error: NoteUI missing TextureRect node!")
	else:
		sprite_display.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		sprite_display.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED

func show_note(clue_data: ClueData, sender_node):
	active_clue_node = sender_node
	
	if text_box:
		text_box.text = clue_data.clue_text
	
	if clue_data.clue_image:
		sprite_display.texture = clue_data.clue_image
		
		var custom_scale = 1.0
		if "ui_image_scale" in clue_data:
			custom_scale = clue_data.ui_image_scale
		
		sprite_display.scale = Vector2(custom_scale, custom_scale)
		
		sprite_display.pivot_offset = sprite_display.size / 2
		
		sprite_display.show()
	else:
		sprite_display.hide()
	
	self.show()
	get_tree().paused = true 

func _unhandled_input(event):
	if not visible: 
		return
	
	if event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		call_deferred("close_note")

func close_note():
	hide()
	get_tree().paused = false
	
	if is_instance_valid(active_clue_node):
		active_clue_node.check_and_pickup()
