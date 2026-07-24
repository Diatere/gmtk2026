extends CharacterBody2D

@export var maxSpeed = 100
@export var minPenaltyMult = 0.25 #Caps the speed penalty that can be applied by external effects
@export var acceleration = 100
@export var friction = 95
@export var bumpPower = 5 #TODO - enemy collision seems to be broken
@export var health = 5
@export var blood = 5
@export var damage = 10

@onready var towerCollision = $TowerCollision
@onready var slowdownCollision = $SlowdownCollision
@onready var enemyCollision = $EnemyCollision

@onready var randDelay = $RandDelay

const finalSpeedMult = 100 #Stops every other speed value from being absurdly big

var path:Array[Vector2]
var nextCell = 0
var moveVelocity:Vector2 = Vector2.ZERO
var speedScaling = 1

func _ready():
	SignalBus.WaveOver.connect(On_Wave_Clear)

func _physics_process(delta):
	if !path.is_empty():
		#Move to next point
		var direction = global_position.direction_to(path[nextCell])
		moveVelocity = moveVelocity.move_toward(direction*maxSpeed, acceleration*delta)
		#Friction
		moveVelocity = moveVelocity.move_toward(Vector2.ZERO, friction*delta)
		#Check if next point is reached (stops incrementing once final cell is reached)
		if position.distance_to(path[nextCell]) < 25 && nextCell < path.size()-1: #Magic number
				nextCell+=1
		#Check enemy collision
		if enemyCollision.Is_Colliding():
			moveVelocity += enemyCollision.Get_Push_Vector()*delta
		#Check tower collision
		if towerCollision.Is_Colliding():
			moveVelocity += towerCollision.Get_Push_Vector()*delta
		#Check for speed penalties
		var penaltyMult = 1
		for area in slowdownCollision.get_overlapping_areas():
			penaltyMult *= area.Get_Slow()
		#Caps speed penalty
		penaltyMult = max(penaltyMult, minPenaltyMult)
		#Apply  speed multipliers
		velocity = moveVelocity*finalSpeedMult*penaltyMult*speedScaling
		move_and_slide()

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
