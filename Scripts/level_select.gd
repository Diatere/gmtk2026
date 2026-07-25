extends Node2D

const gameScene:String = "res://Scenes/game.tscn"

# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.

func Start():
	MenuMusic.stop()
	get_tree().change_scene_to_file(gameScene)

func _on_button_pressed():
	Global.Level = 1
	Start()

func _on_button_2_pressed():
	Global.Level = 2
	Start()
