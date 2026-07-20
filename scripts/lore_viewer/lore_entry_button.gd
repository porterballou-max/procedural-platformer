class_name LoreEntryButton
extends Button

var lore_viewer : LoreViewer

func _on_pressed() -> void:
	lore_viewer.set_active_lore_entry(get_index())
