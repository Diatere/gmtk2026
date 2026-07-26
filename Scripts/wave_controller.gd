extends Node2D

@onready var TEMPEnemyScene = preload("res://Scenes/enemy_base.tscn")
@onready var spawnDelay = $SpawnDelay
@onready var waveTimer = $WaveTimer
@onready var progressBar = $ProgressBar
@onready var progressCounter = $ProgressCounter
@onready var waveCounterLabel = $"Wave counter"
@onready var sunset = $"../Sunset"
@onready var screenNotif = $"../ScreenNotif"

var spawnPosition = Vector2.ZERO
var path:Array[Vector2]

var waveCount = 1
var waveLength:int = 1 #NUmber of enemies spawned
var waveEndDelay:float = 1
var speedScale:float = 1
var damageScale:float = 1
var healthScale:float = 1
var endOfRoundBoost = 0.1

const maxDelayBase:float = 10
const roundScaling = 0.01

signal roundsSurvived(count)

func _ready():
	SignalBus.GameOver.connect(Game_Over)
	sunset.visible = true
	Update_Wave_Label(true)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta):
	#Set timer
	var timeLeft:float = (waveTimer.time_left)
	progressCounter.text = str(timeLeft).pad_decimals(2)
	#Set sunset
	if timeLeft != waveEndDelay:
		var sunsetMod:float = timeLeft/waveEndDelay
		sunset.modulate = Color(sunsetMod, sunsetMod, sunsetMod, 1-sunsetMod)

#Start wave
func Spawn_Wave(toSpawn:Array[PackedScene]):
	sunset.visible = false
	SignalBus.emit_signal("WaveStart")
	screenNotif.DisplayMessage("Rush down!", 0.75)
	progressBar.visible = true
	Update_Wave_Label(false)
	var maxDelay:float = maxDelayBase/float(toSpawn.size())
	for enemyScene in toSpawn:
		#Spawn delay
		#spawnDelay.Start_Rand_Delay(maxDelay/2,maxDelay)
		spawnDelay.Start_Rand_Delay(0, 0.1) #TODO - Switch back
		await spawnDelay.timeout
		#Add enemy
		var enemy:Node = enemyScene.instantiate()
		add_sibling.call_deferred(enemy)
		enemy.Set_Path(path)
		enemy.Scale_Stats(speedScale, damageScale, healthScale)
		enemy.position = spawnPosition
		#Increment progress bar
		progressBar.value += 1
	#Start end of wave timer
	waveTimer.start(waveEndDelay)
	progressCounter.visible = true
	sunset.modulate = Color(0,0,0,0)
	sunset.visible = true

#End wave
func _on_wave_timer_timeout():
	waveCount+=1
	SignalBus.emit_signal("WaveOver", waveCount)
	screenNotif.DisplayMessage("Sun down!", 1.5)
	progressBar.visible = false
	Update_Wave_Label(true)
	Scale_Wave()

#Loads enemies
func _on_tile_map_load_enemies(_path):
	#Set path + spawn position
	path = _path
	spawnPosition = path[0]
	#Setup progress bar
	progressBar.max_value = waveLength
	progressBar.value = progressBar.min_value
	progressCounter.visible = false
	#Spawn wave
	@warning_ignore("unassigned_variable")
	var wave:Array[PackedScene]
	for n in range(waveLength):
		wave.append(TEMPEnemyScene)
	Spawn_Wave(wave)

#Increases enemy stats based on wave
func Scale_Wave():
	waveLength += 1
	match waveCount%3:
		0:
			waveEndDelay += endOfRoundBoost*5
		1:
			damageScale += endOfRoundBoost
			healthScale += endOfRoundBoost
		2:
			speedScale += endOfRoundBoost
	endOfRoundBoost += roundScaling

#Change text on the wave label
func Update_Wave_Label(isNight:bool):
	var timeString:String
	if isNight:
		timeString = "Night "
	else:
		timeString = "Day "
	waveCounterLabel.text = timeString + str(waveCount)

func Game_Over():
	emit_signal("roundsSurvived", waveCount-1)
	queue_free()
