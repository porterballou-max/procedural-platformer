extends Node

# long term progress tracker
# used to save state across multiple scenes 

var player_wins = 0 
var freed_symbols = ''
signal freed_symbols_changed
const ALPHABET = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'

func _ready() -> void:
	# TEST 
	await get_tree().create_timer(0.5).timeout
	_free_new_symbols(1)

func _free_new_symbols(count : int = 1) -> void: 
	for i in count: 
		var remaining_symbols = []
		for chr in ALPHABET:
			if not chr in freed_symbols: 
				remaining_symbols.append(chr)
		var new_symbol = remaining_symbols.pick_random()
		freed_symbols += new_symbol
		print('FREED: ', new_symbol)
	freed_symbols_changed.emit()
	pass 

func player_win() -> void: 
	player_wins += 1
	print('LONG TERM TRACKER SAYS PLAYER WON')
	_free_new_symbols(2)
	
	# if player has not unlocked any vowels 
	var vowels = 'AEIOU'
	var added_vowel
	for chr in vowels:
		if not chr in freed_symbols:
			freed_symbols += chr
			freed_symbols_changed.emit()
			added_vowel = true 
			print('Added ', chr)
			break 
	if not added_vowel:
		_free_new_symbols(1)
	
	pass 
