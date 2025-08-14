extends Control

@export var mulai_button:Button
#@export var level_kuis_scenes:PackedScene
var go_to_kuis
func _ready() -> void:
	go_to_kuis="res://scenes/levels/level_kuis.tscn"
	pass

func _on_mulai_button_pressed() -> void:
	#get_tree().change_scene_to_packed(level_kuis_scenes)\
	$click.play()
	await get_tree().create_timer(1.0).timeout
	get_tree().change_scene_to_file(go_to_kuis)
