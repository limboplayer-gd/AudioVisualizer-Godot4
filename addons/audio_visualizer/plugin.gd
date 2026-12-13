@tool
extends EditorPlugin

func _enter_tree() -> void:
	add_custom_type(
		"AudioVisualizer",
		"Control",
		preload("res://addons/audio_visualizer/audio_visualizer.gd"),
		preload("res://addons/audio_visualizer/icon.svg")
	)

func _exit_tree() -> void:
	remove_custom_type("AudioVisualizer")
