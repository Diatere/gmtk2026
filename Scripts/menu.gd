extends Control

@onready var instructions = $Instructions
@onready var exitInstructions = $ExitInstructions

const levelsScene = "res://Scenes/level_select.tscn"

# Called when the node enters the scene tree for the first time.
func _ready():
	#Play music
	pass # Replace with function body.


func _on_start_pressed():
	#Stop/switch music
	get_tree().change_scene_to_file(levelsScene) #Switch to level select when made


func _on_instruction_pressed():
	Show_Instructions(true)


func _on_quit_pressed():
	get_tree().quit()


func _on_exit_instructions_pressed():
	Show_Instructions(false)

func Show_Instructions(yn:bool):
	instructions.visible = yn
	exitInstructions.visible = yn
