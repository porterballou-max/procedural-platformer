class_name LoseHandler
extends Node

@export var ui : Control
const TITLE =  preload("uid://d3hcjssjkwd31")


func player_lose() -> void: 
	get_tree().paused = true
	ui.visible = true 
	pass 


func _on_retry_button_pressed() -> void:
	get_tree().reload_current_scene()


func _on_title_button_pressed() -> void:
	get_tree().quit()
