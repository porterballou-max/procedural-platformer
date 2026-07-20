extends Control

@onready var flag_l: ColorRect = $FlagL
@onready var flag_r: ColorRect = $FlagR
@onready var player: Player = $"../../Player"
@onready var guy: TextureRect = $Player
const POINTER = preload("uid://dum7ods5kurbx")


var timer = 0 
var bound_l = -1440.0
var bound_r = 1424.0 
const FLAG_YES = preload("uid://bbdisedfsq7bl")
const FLAG_END = preload("uid://x7odg1ay8oxw")

func _process(delta: float) -> void:
	# get normalized position between flags 
	var normalized_position = (player.position.x-bound_l) / (bound_r-bound_l)
	#print(normalized_position)
	guy.position.x = normalized_position * (size.x-guy.size.x)
	pass 


func _on_player_touched_flag(flag : Flag) -> void:
	
	# home stretch or complete 
	if player.flag_a and player.flag_b: 
		if flag.position.x > 0: 
			pass
			flag_l.modulate = Color.RED
			guy.flip_h = true  
		else:
			flag_r.modulate = Color.RED
			pass
			#flag_r.texture = FLAG_END
		guy.texture = POINTER
		pass 
	
	# change flag color 
	if flag.position.x < 0: 
		flag_l.modulate = Color.CADET_BLUE
		pass 
	else:
		flag_r.modulate = Color.CADET_BLUE
		pass 
