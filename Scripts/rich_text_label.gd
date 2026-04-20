extends RichTextLabel

@onready var sfx = $AudioStreamPlayer2D
var last_visible_chars: int = 0

func _process(_delta):
	var sound_trigger_index = get_total_character_count() * visible_ratio * 2.0
	
	if int(sound_trigger_index) > last_visible_chars:
		play_talk_sound()
			
	last_visible_chars = int(sound_trigger_index)

func play_talk_sound():
	if not sfx.playing:
		sfx.pitch_scale = randf_range(0.9, 1.1)
		sfx.play()
