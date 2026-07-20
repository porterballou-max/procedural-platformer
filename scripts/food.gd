extends Area2D

func _on_body_entered(body: Node2D) -> void:
	if body.has_method('get_hunger_component'):
		var hunger_component : HungerComponent = body.get_hunger_component()
		hunger_component.change_points(20.0) 
		queue_free()
