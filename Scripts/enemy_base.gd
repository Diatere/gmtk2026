extends CharacterBody2D

@export var maxSpeed = 90
@export var maxPenalty:float = 0.7 #Caps the speed penalty that can be applied by external effects
@export var minPenalty:float = 0.15 #Extra penalty applied for being in any slow aura
@export var acceleration = 300
@export var friction = 290
@export var riverPenalty:float = 0.5
@export var riverFriction:float = 5
@export var health:float = 5
@export var blood = 9
@export var damage:float = 10
@export var spawnBoost:float = 3
@export var randRange:float = 0.3

@onready var sprite = $Sprite2D
@onready var towerCollision = $TowerCollision
@onready var slowdownCollision = $SlowdownCollision
@onready var riverCollision = $RiverCollision

const finalSpeedMult = 10 #Stops every other speed value from being absurdly big
const spriteSheetX = 3
const spriteSheetY = 2
const spriteSize = 4
const playArea:Rect2 = Rect2(40, 38, 660, 596)

var path:Array[Vector2]
var nextCell = 0
var moveVelocity:Vector2 = Vector2.ZERO
var speedScaling:float = 1
var speedPenalty:float = 0

func _ready():
	SignalBus.WaveOver.connect(On_Wave_Clear)
	SignalBus.Failsafe.connect(Die)
	#Randomise sprite
	var rng = RandomNumberGenerator.new()
	var spritePos = Vector2(rng.randi_range(1, spriteSheetX)-1, rng.randi_range(1, spriteSheetY)-1)
	sprite.region_rect = Rect2(spritePos*spriteSize, Vector2(spriteSize, spriteSize))
	#Randomise stats
	maxSpeed *= rng.randf_range(1, 1+randRange)
	acceleration *= rng.randf_range(1, 1+randRange/2)
	sprite.scale *= rng.randf_range(1, 1+randRange)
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
		#Check tower collision
		var collisionVelocity = Vector2.ZERO
		if towerCollision.Is_Colliding():
			collisionVelocity += towerCollision.Get_Push_Vector()*delta
		#Check river collision
		var inRiver = riverCollision.get_overlapping_areas().size() > 0
		#Friction
		var bonusFriction = 0
		if inRiver:
			bonusFriction = riverFriction
		moveVelocity = moveVelocity.move_toward(Vector2.ZERO, (friction+bonusFriction)*delta*(1/spawnBoost))
		if spawnBoost != 1:
			spawnBoost = max(1, spawnBoost*0.75)
		#Check for speed penalties
			#Each slowdown area increases the max possible slowdown, and increments current slowdown
		var localMaxPenalty:float = 0
		for area in slowdownCollision.get_overlapping_areas():
			var slowDown = area.Get_Slow()
			localMaxPenalty += slowDown
			speedPenalty += slowDown/25
		#Caps speed penalty
		speedPenalty = min(speedPenalty, maxPenalty)
		#Reduce speed penalty when relevant
		if speedPenalty > localMaxPenalty:
			speedPenalty = max(0, speedPenalty-max(speedPenalty/100, maxPenalty/1000))
		#Apply flat penalty
		var flatPenalty = 0
		if speedPenalty > 0:
			flatPenalty = minPenalty
		#Convert speed penalty to multiplier
		var penaltyMult = 1-(speedPenalty + flatPenalty)
		#Apply speed multipliers (including sprite change)
		velocity = (moveVelocity*penaltyMult + collisionVelocity) *finalSpeedMult * speedScaling
		modulate = Color(penaltyMult, penaltyMult, 1)
		#Check for river speed penalty
		if inRiver:
			velocity *= riverPenalty 
		move_and_slide()
		#Ensure not clipped outside of play area
		if !playArea.has_point(global_position):
			global_position.x = max(min(global_position.x, playArea.position.x + playArea.size.x), playArea.position.x)
			global_position.y = max(min(global_position.y, playArea.position.y + playArea.size.y), playArea.position.y)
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
	#Freeze the enemy & add blood
	SignalBus.emit_signal("AddBlood", blood)
	friction=acceleration*1.5
	damage = 0

func Hit(dmg:int):
	health-=dmg
	if health <= 0:
		Die()

func Die():
	queue_free()

func _on_tower_collision_deal_damage(area):
	if damage > 0:
		area.Hit(damage)
