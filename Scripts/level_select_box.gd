extends Control

signal selected

func _on_menu_button_pressed():
	emit_signal("selected")
