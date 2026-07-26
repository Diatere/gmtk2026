extends Node2D

@onready var buttons = $"../MenuButtons"
@onready var backButton = $Back

const menuScene = "res://Scenes/menu.tscn"
const gameScene = "res://Scenes/game.tscn"

# Called when the node enters the scene tree for the first time.
func _ready():
	visible = false

func _process(_delta):
	if (Input.is_action_just_pressed("pause")):
		pause()

func pause():
	#Pauses/unpauses game + displays an overlay if one is passed
	var pauseState = !get_tree().paused
	get_tree().paused = pauseState
	visible = pauseState
	buttons.visible = pauseState
	backButton.visible = pauseState

func SwitchScene(scene:String):
	#Unpause if paused
	get_tree().paused = false
	get_tree().change_scene_to_file(scene)

func _on_restart_pressed():
	SwitchScene(gameScene)

func _on_menu_pressed():
	SwitchScene(menuScene)

func _on_back_pressed():
	pause()
