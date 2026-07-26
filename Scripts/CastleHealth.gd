extends Node2D

@onready var progressBar = $ProgressBar

# Called when the node enters the scene tree for the first time.
func _ready():
	SignalBus.CastleHit.connect(Update)

func Update(health:float):
	progressBar.value = health
