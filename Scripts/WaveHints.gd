extends Label

@export var hints:Array[String]
@export var finalHint:String = "Congratulations on surviving so long - you've seen all available advice. Good luck on your own!"

func _ready():
	SignalBus.WaveStart.connect(Hide)
	SignalBus.WaveOver.connect(DisplayHint)
	DisplayHint(1)

#Displays a hint corresponding to the wave
func DisplayHint(wave:int):
	visible = true
	if wave <= hints.size():
		text = hints[wave-1]
	else:
		text = finalHint

func Hide():
	visible = false
