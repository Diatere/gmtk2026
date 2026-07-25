extends CharacterBody2D

@onready var tileMap = $"../TileMap"
@onready var timer = $Timer
@onready var collision = $EnemyCollision

var targets:Array[Node2D]

const delay:float = 0.06

func _physics_process(_delta):
	if !targets.is_empty():
		#global_position = targets[0].global_position
		pass

func Harvest():
	var castlePos = tileMap.M2L_Offset(tileMap.castleTileCoords)
	position = castlePos
	visible = true
	collision.monitoring = true
	for target in targets:
		timer.start(delay)
		await timer.timeout
		if target != null:
			global_position = target.global_position
	timer.start(delay)
	await timer.timeout
	position = castlePos
	timer.start(delay)
	await timer.timeout
	visible = false
	collision.monitoring = false

func _on_tile_map_enemy_positions(positions):
	targets = positions
	Harvest()

func _on_enemy_collision_body_entered(body):
	body.Harvest()
