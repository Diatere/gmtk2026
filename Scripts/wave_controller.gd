extends Node2D

@onready var TEMPEnemyScene = preload("res://Scenes/enemy_base.tscn")
@onready var spawnDelay = $SpawnDelay
@onready var waveTimer = $WaveTimer
@onready var progressBar = $ProgressBar
@onready var progressCounter = $ProgressCounter

var spawnPosition = Vector2.ZERO
var waveLength:int = 10
var waveEndDelay:float = 5
var path:Array[Vector2]

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta):
	progressCounter.text = str(waveTimer.time_left).pad_decimals(2)

#Start wave
func Spawn_Wave(toSpawn:Array[PackedScene]):
	SignalBus.emit_signal("WaveStart")
	for enemyScene in toSpawn:
		#Spawn delay
		spawnDelay.Start_Rand_Delay(0.2,0.4)
		await spawnDelay.timeout
		#Add enemy
		var enemy:Node = enemyScene.instantiate()
		add_sibling.call_deferred(enemy)
		enemy.Set_Path(path)
		enemy.position = spawnPosition
		#Increment progress bar
		progressBar.value += 1
	#Start end of wave timer
	waveTimer.start(waveEndDelay)
	progressCounter.visible = true

#End wave
func _on_wave_timer_timeout():
	SignalBus.emit_signal("WaveOver")
	waveLength += 2
	waveEndDelay += 0.75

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
