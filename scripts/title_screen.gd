extends Node

@export var rich_text_label : RichTextLabel

const LEVEL = preload("uid://cdqumcxccaes5")

func _ready() -> void: 
	_do_typewriter_intro()
	pass 

func _do_typewriter_intro() -> void: 
	
	rich_text_label.visible_characters = 0
	await get_tree().create_timer(1.0).timeout
	
	while (rich_text_label.visible_characters < rich_text_label.text.length()-1): 
		
		# skip 
		if Input.is_key_pressed(KEY_P): 
			break 
		
		rich_text_label.visible_characters += 1
		
		var latest_character = rich_text_label.text[rich_text_label.visible_characters]
		
		var wait_time = 0.05
		if latest_character == '.': 
			wait_time = 0.25
		
		await get_tree().create_timer(wait_time).timeout
		pass 
	
	rich_text_label.visible_characters = -1 
	
	while (1==1): 
		
		await get_tree().create_timer(0.01).timeout
		
		if Input.is_key_pressed(KEY_Y): 
			rich_text_label.add_text('Y')
			await get_tree().create_timer(0.05).timeout
			get_tree().change_scene_to_packed(LEVEL)
			break 
			pass 
		elif Input.is_key_pressed(KEY_N): 
			rich_text_label.add_text('N')
			await get_tree().create_timer(0.05).timeout
			get_tree().quit()
			break 
			pass 
	
	pass 
