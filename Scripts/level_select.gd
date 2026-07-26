extends Node2D

const gameScene:String = "res://Scenes/game.tscn"
const menuScene:String = "res://Scenes/menu.tscn"

# Called when the node enters the scene tree for the first time.
func _process(_delta):
	if (Input.is_action_just_pressed("pause")):
		get_tree().change_scene_to_file(menuScene)

func Start():
	MenuMusic.stop()
	get_tree().change_scene_to_file(gameScene)

func _on_back_pressed():
	get_tree().change_scene_to_file(menuScene)

func _on_lvl_1_selected():
	Global.Level = 1
	Start()

func _on_lvl_2_selected():
	Global.Level = 2
	Start()

func _on_lvl_3_selected():
	Global.Level = 3
	Start()
