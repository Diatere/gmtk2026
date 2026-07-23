extends Node2D

@onready var enemyScene = preload("res://Scenes/enemy_base.tscn")
@onready var timer = $Timer

const waveLength:int = 5

var path:Array[Vector2]

# Called when the node enters the scene tree for the first time.
func _ready():
	SignalBus.SpawnWave.connect(Spawn_Wave)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta):
	pass

func Spawn_Wave(toSpawn:Array[PackedScene]):
	for n in waveLength:
		var enemy:Node = toSpawn[n].instantiate()
		add_sibling.call_deferred(enemy)
		enemy.Set_Path(path)
		timer.start(1) #Magic number
		await timer.timeout


func _on_tile_map_wave_start(_path):
	#Set path
	path = _path
	#Spawn wave
	var wave:Array[PackedScene]
	for n in range(5):
		wave.append(enemyScene)
	Spawn_Wave(wave)
