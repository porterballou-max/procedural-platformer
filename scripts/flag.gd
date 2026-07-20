class_name Flag 
extends Area2D

@onready var sprite_2d: Sprite2D = $Sprite2D
const FLAG_YES = preload("uid://bbdisedfsq7bl")
@onready var collision_shape_2d: CollisionShape2D = $CollisionShape2D


func _on_body_entered(body: Node2D) -> void:
	if body is Player: 
		body.on_touched_flag(self)
		sprite_2d.texture = FLAG_YES 
