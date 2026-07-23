extends CharacterBody2D

@export var baseMaxSpeed = 450
@export var minPenaltyMult = 0.25
@export var acceleration = 1200
@export var friction = 1000
@export var health = 5
@export var blood = 5
@export var damage = 1

@onready var enemyCollision = $EnemyCollision
@onready var towerCollision = $TowerCollision
@onready var slowdownCollision = $SlowdownCollision
@onready var randDelay = $RandDelay

var path:Array[Vector2]
var nextCell = 0

const enemyBumpPower = 200
const towerBumpPower = 10000

func _ready():
	SignalBus.WaveOver.connect(On_Wave_Clear)

func _physics_process(delta):
	if nextCell < path.size() && !path.is_empty():
		#Check for speed penalties
		var maxSpeed = baseMaxSpeed
		for area in slowdownCollision.get_overlapping_areas():
			maxSpeed *= area.Get_Slow()
		#Caps speed penalty
		maxSpeed = max(maxSpeed, baseMaxSpeed*minPenaltyMult)
		#Move to next point
		var direction = global_position.direction_to(path[nextCell])
		velocity = velocity.move_toward(direction*maxSpeed, acceleration*delta)
		#Friction
		velocity = velocity.move_toward(Vector2.ZERO, friction*delta)
		#Check if next point is reached
		if position.distance_to(path[nextCell]) < maxSpeed/10: #Magic number
			nextCell+=1
		#Check enemy collision
		if enemyCollision.Is_Colliding():
			velocity += enemyCollision.Get_Push_Vector()*delta*enemyBumpPower
		#Check tower collision
		if towerCollision.Is_Colliding():
			velocity += towerCollision.Get_Push_Vector()*delta*towerBumpPower #TODO - Change so that towers have their own bump power
		move_and_slide()

func Set_Path(_path):
	path = _path

#Small random delay to death time
func On_Wave_Clear():
	#Freeze the enemy before the death delay
	friction=acceleration*1.2
	damage = 0
	randDelay.Start_Rand_Delay(0, 0.75)
	#TODO - create some kind of death effect

func Die():
	queue_free()

func _on_rand_delay_timeout():
	SignalBus.emit_signal("AddBlood", blood)
	Die()

func _on_tower_collision_deal_damage(area):
	if damage > 0:
		area.Hit(damage)
