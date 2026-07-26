extends Node2D

@onready var fade = $Fade
@onready var popup = $"../ScreenNotif"
@onready var label = $MarginContainer/Label
@onready var menuButtons = $"../MenuButtons"

var dying = false

const fadeRate = 1

# Called when the node enters the scene tree for the first time.
func _ready():
	SignalBus.GameOver.connect(Game_Over)
	fade.modulate = Color(1,1,1,0)
	label.modulate = Color(1,1,1,-1) #- to make slight delay


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	#Handle fade in
	if dying:
		if fade.modulate.a < 1:
			fade.modulate.a += fadeRate*delta
		elif label.modulate.a < 1.5:
			label.modulate.a += fadeRate*delta
		else:
			menuButtons.visible = true
			dying = false #cant dying if you're dead

func Game_Over():
	visible = true
	popup.DisplayMessage("Count down...", -1, true)
	dying = true

func _on_wave_controller_rounds_survived(count):
	label.text = "You survived " + str(count) + " days."
