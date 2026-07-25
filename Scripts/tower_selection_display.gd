extends Control

@export var followMouse:bool = false

@onready var sprite = $Sprite2D

var isReady:bool = false
var towerScene:PackedScene #Warning! Only let towers be loaded into this

# Called when the node enters the scene tree for the first time.
func _ready():
	SignalBus.WaveStart.connect(Wave_Start)
	SignalBus.WaveOver.connect(Wave_End)
	isReady = true

func _process(_delta):
	if followMouse:
		position = get_global_mouse_position()

#Easy way to load a tower, move it, and display it
func Load_And_Display(_towerScene:PackedScene, _position:Vector2=position):
	position = _position
	towerScene = _towerScene
	Display_Tower()

#Displays a tower's sprite
func Display_Tower():
	if !towerScene == null:
		if !isReady:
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

func Wave_End(_ignore):
	visible = true
	print("Bye")
