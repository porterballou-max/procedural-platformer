class_name HungerBar
extends TextureProgressBar

@export var hunger_holder : Node
@export var anim_player : AnimationPlayer
var hunger_component : HungerComponent

func _ready() -> void:
	min_value = 0
	max_value = 1
	hunger_component = hunger_holder.get_hunger_component()
	hunger_component.points_changed.connect(self.on_hunger_component_points_changed)
	
func on_hunger_component_points_changed(old_points : float, change_amount : float) -> void:
	if change_amount < -2: 
		anim_player.play(&'hurt')
	value = hunger_component.current_points/hunger_component.max_points
	pass 
