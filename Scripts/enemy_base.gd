extends CharacterBody2D

@export var maxSpeed = 90
@export var maxPenalty:float = 0.75 #Caps the speed penalty that can be applied by external effects
@export var acceleration = 300
@export var friction = 290
@export var riverPenalty:float = 0.5
@export var health:float = 5
@export var blood = 5
@export var damage:float = 10
@export var spawnBoost:float = 3
@export var randRange:float = 0.3

@onready var sprite = $Sprite2D
@onready var towerCollision = $TowerCollision
@onready var slowdownCollision = $SlowdownCollision
@onready var enemyCollision = $EnemyCollision
@onready var riverCollision = $RiverCollision

const finalSpeedMult = 10 #Stops every other speed value from being absurdly big
const spriteSheetX = 3
const spriteSheetY = 2
const spriteSize = 4

var path:Array[Vector2]
var nextCell = 0
var moveVelocity:Vector2 = Vector2.ZERO
var speedScaling:float = 1
var speedPenalty:float = 0

func _ready():
	SignalBus.WaveOver.connect(On_Wave_Clear)
	#Randomise sprite
	var rng = RandomNumberGenerator.new()
	var spritePos = Vector2(rng.randi_range(1, spriteSheetX)-1, rng.randi_range(1, spriteSheetY)-1)
	sprite.region_rect = Rect2(spritePos*spriteSize, Vector2(spriteSize, spriteSize))
	#Randomise stats
	maxSpeed *= rng.randf_range(1, 1+randRange)
	acceleration *= rng.randf_range(1, 1+randRange/2)
	scale *= rng.randf_range(1, 1+randRange)
	#Randomise initial velocity + position
	moveVelocity = Vector2(rng.randf_range(-randRange*100, randRange*100), rng.randf_range(-randRange*100, randRange*100))
	global_position += Vector2(rng.randf_range(-randRange*10, randRange*10), rng.randf_range(-randRange*10, randRange*10))

func _physics_process(delta):
	if !path.is_empty():
		#Move to next point
		var direction = global_position.direction_to(path[nextCell])
		moveVelocity = moveVelocity.move_toward(direction*maxSpeed, acceleration*delta)
		#Set sprite direction
		sprite.set_flip_h(direction.x < 0)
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
		#Apply speed multipliers (including sprite change)
		velocity = (moveVelocity*(1-speedPenalty) + collisionVelocity) *finalSpeedMult * speedScaling
		modulate = Color(1-speedPenalty, 1-speedPenalty, 1)
		#Check for river speed penalty
		if riverCollision.get_overlapping_areas().size() > 0:
			velocity *= riverPenalty 
		move_and_slide()
		#Ensures collision velocity impacts susequent ticks
			#Done seperately so that collision velocity isn't reduced by slowdown
		moveVelocity += collisionVelocity

func Set_Path(_path):
	path = _path

func Scale_Stats(speedMult:float, damageMult:float, healthMult:float):
	damage*=damageMult
	speedScaling*=speedMult
	health*=healthMult

#Small random delay to death time
func On_Wave_Clear(_ignore):
	#Freeze the enemy
	friction=acceleration*1.5
	damage = 0

#Called when count gets them
func Harvest():
	SignalBus.emit_signal("AddBlood", blood)
	Die()

func Hit(dmg:int):
	health-=dmg
	if health <= 0:
		Die()

func Die():
	queue_free()

func _on_tower_collision_deal_damage(area):
	if damage > 0:
		area.Hit(damage)
