extends Node2D

@onready var musBase = $Base
@onready var musNight = $Night
@onready var musDay = $Day

var dayVolume = muteVolume

const baseVolume = 0
const muteVolume = -35
const changeRate:float = 0.25

func _ready():
	SignalBus.WaveStart.connect(Start_Day)
	SignalBus.WaveOver.connect(Start_Night)
	musBase.volume_db = baseVolume
	musNight.volume_db = baseVolume
	musDay.volume_db = muteVolume

func _process(_delta):
	var volChange = Get_Volume_Change()
	if volChange != 0:
		musDay.volume_db += volChange
		musNight.volume_db -= volChange

func Get_Volume_Change() -> float:
	var checkVol = musDay.volume_db
	if checkVol < dayVolume:
		return changeRate
	elif checkVol > dayVolume:
		return -changeRate
	else:
		return 0

func Start_Day():
	dayVolume = baseVolume

func Start_Night(_ignore):
	dayVolume = muteVolume
