class_name LoreViewer
extends Control

@export var lore_entry_buttons_container : Control
@export var cipher_value_label : RichTextLabel
@export var current_entry_label : RichTextLabel 
@export var alphabet_label : RichTextLabel 
@export var alphabet_symbol_locked_color : Color
@export var alphabet_symbol_freed_color : Color 
@export var audio_player : AudioStreamPlayer
@export var sfx_entry_open : AudioStream
@export var sfx_cipher_step : AudioStream
const ENTRIES_COUNT := 9 
const LORE_ENTRY_BUTTON = preload("uid://bpie2as4t65ub")

var CIPHER_VALUE = 0

var prev_btn : Button 
var entry_text = ''

func _on_freed_symbols_changed() -> void:
	refresh_current_entry_label()
	refresh_alphabet_label()
	pass 
	
func _input(event):
	if event is InputEventMouseButton and event.pressed:
		print(get_viewport().gui_get_hovered_control())

func _ready() -> void:
	cipher_value_label.text = str(CIPHER_VALUE)
	PROGRESS_TRACKER.freed_symbols_changed.connect(_on_freed_symbols_changed)
	# generate buttons for each lore entry 
	for i in ENTRIES_COUNT:
		var new_button : Button = LORE_ENTRY_BUTTON.instantiate()
		new_button.pressed.connect(_on_lore_entry_button_pressed, Object.ConnectFlags.CONNECT_APPEND_SOURCE_OBJECT)
		lore_entry_buttons_container.add_child(new_button)
		pass 

func cipherize_string(s : String, offset : int): 
	var ret = ''
	for chr in s: 
		print('CIPHERIZE ', chr)
		ret += cipherize(chr, offset)
	return ret 

# applies a caesar cipher to the given character
func cipherize(chr : String, offset : int):
	
	var was_lowercase := chr.to_upper() != chr
	
	if not chr.length() == 1:
		return chr 
	if not chr.to_upper() in PROGRESS_TRACKER.ALPHABET:
		return chr 
	
	var indx := PROGRESS_TRACKER.ALPHABET.find(chr.to_upper())
	var cs_len := PROGRESS_TRACKER.ALPHABET.length()
	var nindx : int = indx + offset
	
	while (nindx >= cs_len): 
		nindx -= cs_len 
	while (nindx < 0):
		nindx += cs_len
	
	#print(indx, '-->', nindx)
	
	var ret = PROGRESS_TRACKER.ALPHABET[nindx]
	
	if was_lowercase:
		ret = ret.to_lower()
	
	return ret 

func refresh_current_entry_label() -> void: 
	var text_string = ''
	# iterate through every character in string 
	for i in entry_text.length(): 
		# get current character put through caesar cipher 
		var chr = cipherize(entry_text[i], CIPHER_VALUE)
		# if current character is a letter of the ALPHABET
		if chr.to_upper() in PROGRESS_TRACKER.ALPHABET: 
			
			# if current character is unlocked
			if chr.to_upper() in PROGRESS_TRACKER.freed_symbols: 
				text_string += chr
			else:
				text_string += '?'
		else:
			text_string += chr
	
	current_entry_label.text = text_string 
	
	pass 

func refresh_alphabet_label() -> void:
	alphabet_label.text = ''
	var ctr := 0 
	for chr in PROGRESS_TRACKER.ALPHABET: 
		# color based on unlock status 
		if not chr in PROGRESS_TRACKER.freed_symbols: 
			alphabet_label.push_color(alphabet_symbol_locked_color)
		else:
			alphabet_label.push_color(alphabet_symbol_freed_color)
		alphabet_label.add_text(chr)
		# wrap 
		ctr += 1 
		if ctr > 6: 
			ctr = 0 
			alphabet_label.newline()

func _on_cipher_down_button_pressed() -> void:
	CIPHER_VALUE -= 1
	cipher_value_label.text = str(CIPHER_VALUE)
	refresh_current_entry_label()
	_do_sfx_cipher_step()

func _on_cipher_up_button_pressed() -> void:
	CIPHER_VALUE += 1
	cipher_value_label.text = str(CIPHER_VALUE)
	refresh_current_entry_label()
	_do_sfx_cipher_step()

func _on_lore_entry_button_pressed(button : Button) -> void:
	if prev_btn: 
		prev_btn.modulate = Color('d0d0d0')
	button.modulate = Color.WHITE
	prev_btn = button 
	var entry_index = button.get_index()
	var entry_path = "res://resources/entries/lore_" + str(entry_index) + '.tres'
	print(entry_path)
	var entry : LoreEntry = load(entry_path)
	entry_text = cipherize_string(entry.text, entry.caesar_offset)
	print(entry_text)
	refresh_current_entry_label()
	
	var pitch_offset = lerp(-0.3, 0.3, float(entry_index)/float(ENTRIES_COUNT))
	audio_player.pitch_scale = 1 + pitch_offset
	audio_player.stream = sfx_entry_open
	audio_player.play()

func _on_hide_button_pressed() -> void:
	visible = false 

func _do_sfx_cipher_step() -> void:
	var alphabet_length = PROGRESS_TRACKER.ALPHABET.length()
	var pitch_hint = clampi(CIPHER_VALUE, -alphabet_length, alphabet_length)
	var pitch_offset = lerp(0.0, 0.9, float(pitch_hint)/float(alphabet_length))
	audio_player.pitch_scale = 1 + pitch_offset
	audio_player.stream = sfx_cipher_step
	audio_player.play()
