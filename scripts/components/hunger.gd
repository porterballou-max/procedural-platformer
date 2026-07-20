class_name HungerComponent
extends Resource 

@export var max_points := 100.0 
@export var current_points := 100.0 
@export var decay_rate := 2.5 
signal points_changed(old_points : float, points_applied : float)

func change_points(amount : float) -> void:
	var old = current_points
	current_points = clampf(current_points+amount, 0, max_points)
	points_changed.emit(old, amount)

func update(delta : float) -> void:
	# Slowly decay over time 
	change_points(-decay_rate*delta)
	pass 
