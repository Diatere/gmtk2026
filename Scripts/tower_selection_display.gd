extends Control

@export var towerScene:PackedScene #Warning! Only let towers be loaded into this

@onready var sprite = $Sprite2D

# Called when the node enters the scene tree for the first time.
func _ready():
	SignalBus.WaveStart.connect(Wave_Start)
	SignalBus.WaveOver.connect(Wave_End)

#Easy way to load a tower, move it, and display it
func Load_And_Display(_position:Vector2, _towerScene:PackedScene):
	position = _position
	towerScene = _towerScene
	Display_Tower()

#Displays a tower's sprite
func Display_Tower():
	if !towerScene == null:
		await ready
		#Creates a tower, copies its texture, then deletes it
			#There has GOT to be a better way of doing this
		var tower = towerScene.instantiate()
		add_child.call_deferred(tower)
		await tower.ready
		sprite.texture = tower.sprite.texture
		tower.queue_free()

func Wave_Start():
	visible = false
	print("Hi")

func Wave_End():
	visible = true
	print("Bye")
