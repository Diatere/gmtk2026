extends CharacterBody2D

@onready var tileMap = $"../TileMap"
@onready var timer = $Timer
@onready var collision = $EnemyCollision

@export var maxSpeed:float = 100
@export var acceleration = 9999

var targets:Array[Vector2]
var currentTarget:Vector2 = emptyTarget
var castlePos:Vector2
var waiting:bool = false
var returning:bool = false

const emptyTarget:Vector2 = Vector2(-999999, -999999)
const delay:float = 0.06
const speedMult = 10

signal targets_updated

func _ready():
	SignalBus.WaveOver.connect(Begin_Harvest)
	SignalBus.WaveStart.connect(End_Harvest) #Stops animation if next wave is started before its over

func _physics_process(delta):
	if !currentTarget == emptyTarget:
		#move to target
		var direction = global_position.direction_to(currentTarget)
		velocity = velocity.move_toward(direction*maxSpeed*speedMult, delta*acceleration)
		move_and_slide()
		#Find new target when reached
		if global_position.distance_to(currentTarget) < maxSpeed:
			Set_Target()
	elif returning:
		var direction = global_position.direction_to(castlePos)
		velocity = velocity.move_toward(direction*maxSpeed*speedMult, delta*acceleration)
		move_and_slide()
		if global_position.distance_to(castlePos) < maxSpeed/10:
			End_Harvest()

func Set_Target():
	tileMap.Get_Enemy_Positions()
	if waiting:
		await targets_updated
		waiting = true
	#Find closest target
	var closestTarget:Vector2 = emptyTarget
	var closestDistance = global_position.distance_to(closestTarget)
	for target in targets:
		var newDistance = global_position.distance_to(target)
		if newDistance < closestDistance:
			closestTarget = target
			closestDistance = newDistance
	#Update current target
	currentTarget = closestTarget
	#Begin end sequence if no target was found
	if currentTarget == emptyTarget:
		returning = true

func Begin_Harvest(_ignore):
	if waiting:
		await targets_updated
		waiting = true
	castlePos = tileMap.M2L_Offset(tileMap.castleTileCoords)
	position = castlePos
	visible = true
	collision.monitoring = true
	Set_Target()

func End_Harvest():
	returning = false
	visible = false
	collision.monitoring = false
	#Despawns any enemies which were missed
	SignalBus.emit_signal("Failsafe")

func _on_tile_map_enemy_positions(_targets):
	targets = _targets
	emit_signal("targets_updated")

func _on_enemy_collision_body_entered(body):
	body.Die()

func _on_targets_updated():
	waiting = false
