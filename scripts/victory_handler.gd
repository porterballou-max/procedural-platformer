class_name VictoryHandler
extends Node

@export var ui : Control 
@export var lore_view_ui : Control 
const TITLE =  preload("uid://d3hcjssjkwd31")

func player_win() -> void: 
	PROGRESS_TRACKER.player_win()
	get_tree().paused = true 
	ui.visible = true 
	pass 

func _on_replay_button_pressed() -> void:
	get_tree().reload_current_scene()

func _on_title_button_pressed() -> void:
	get_tree().quit()

func _on_view_data_button_pressed() -> void:
	lore_view_ui.visible = true 
