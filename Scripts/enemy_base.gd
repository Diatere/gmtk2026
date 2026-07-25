extends CharacterBody2D

@export var maxSpeed = 115
@export var maxPenalty:float = 0.75 #Caps the speed penalty that can be applied by external effects
@export var acceleration = 315
@export var friction = 300
@export var health = 495
@export var blood = 5
@export var damage = 10
@export var spawnBoost:float = 5

@onready var towerCollision = $TowerCollision
@onready var slowdownCollision = $SlowdownCollision
@onready var enemyCollision = $EnemyCollision

@onready var randDelay = $RandDelay

const finalSpeedMult = 10 #Stops every other speed value from being absurdly big

var path:Array[Vector2]
var nextCell = 0
var moveVelocity:Vector2 = Vector2.ZERO
var speedScaling = 1
var speedPenalty:float = 0

func _ready():
	SignalBus.WaveOver.connect(On_Wave_Clear)

func _physics_process(delta):
	if !path.is_empty():
		#Move to next point
		var direction = global_position.direction_to(path[nextCell])
		moveVelocity = moveVelocity.move_toward(direction*maxSpeed, acceleration*delta)
		#Check if next point is reached (stops incrementing once final cell is reached)
		if position.distance_to(path[nextCell]) < 25 && nextCell < path.size()-1: #Magic number
				nextCell+=1
		#Check enemy collision
		var collisionVelocity = Vector2.ZERO
		if enemyCollision.Is_Colliding():
			collisionVelocity += enemyCollision.Get_Push_Vector()*delta
		#Check tower collision
		if towerCollision.Is_Colliding():
			collisionVelocity += towerCollision.Get_Push_Vector()*delta
		#Friction
		moveVelocity = moveVelocity.move_toward(Vector2.ZERO, friction*delta*(1/spawnBoost))
		if spawnBoost != 1:
			spawnBoost = max(1, spawnBoost*0.75)
		#Check for speed penalties
			#Each slowdown area increases the max possible slowdown, and increments current slowdown
		var localMaxPenalty:float = 0
		for area in slowdownCollision.get_overlapping_areas():
			var slowDown = area.Get_Slow()
			localMaxPenalty += slowDown
			speedPenalty += slowDown/100
		#Caps speed penalty
		speedPenalty = min(speedPenalty, maxPenalty)
		#Reduce speed penalty when relevant
		if speedPenalty > localMaxPenalty:
			speedPenalty = max(0, speedPenalty-max(speedPenalty/100, maxPenalty/1000))
		#Apply speed multipliers
		velocity = (moveVelocity*(1-speedPenalty) + collisionVelocity) *finalSpeedMult * speedScaling
		move_and_slide()
		moveVelocity += collisionVelocity

func Set_Path(_path):
	path = _path

func Scale_Stats(speedMult:float, damageMult:float):
	damage*=damageMult
	speedScaling*=speedMult

#Small random delay to death time
func On_Wave_Clear(_ignore):
	SignalBus.emit_signal("AddBlood", blood)
	#Freeze the enemy before the death delay
	friction=acceleration*1.2
	damage = 0
	randDelay.Start_Rand_Delay(0, 0.25)
	#TODO - create some kind of death effect

func Die():
	queue_free()

func _on_rand_delay_timeout():
	Die()

func _on_tower_collision_deal_damage(area):
	if damage > 0:
		area.Hit(damage)
