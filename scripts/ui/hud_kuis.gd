extends Control

@export var mulai_button:Button
@export var level_kuis_scenes:PackedScene

func _ready() -> void:
	
	pass

func _on_mulai_button_pressed() -> void:
	get_tree().change_scene_to_packed(level_kuis_scenes)
