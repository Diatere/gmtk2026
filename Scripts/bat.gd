extends CharacterBody2D

@export var baseMaxSpeed:float = 300
@export var baseAcceleration:float = 125
@export var baseFriction:float = 75
@export var wanderRadius:int = 75
@export var chaseRadius:int = 300

@export var chaseSpeedBoost:float = 125
@export var chaseAccelBoost:float = 500
@export var chaseFrictionBoost:float = 400

@onready var searchArea = $Search
@onready var sprite = $AnimatedSprite2D

var maxSpeed:float = baseMaxSpeed
var acceleration:float = baseAcceleration
var friction:float = baseFriction
var spawnPos:Vector2
var wanderTarget:Vector2
var chaseTarget:Node2D = null


const finalSpeedMult = 100
const wanderTargetDistance = 25

signal Collide

func _ready():
	spawnPos = global_position
	sprite.play()
	Choose_New_Wander_Target()

func _physics_process(delta):
	#Decides whether to chase or wander
	if chaseTarget != null:
		#Chase if in range
		if Target_In_Range(chaseTarget.global_position, chaseRadius):
			Accelerate_Toward_Point(chaseTarget.global_position, delta)
		else:
			#Forget target
			chaseTarget = null
			searchArea.monitoring = true
			maxSpeed = baseMaxSpeed
			acceleration = baseAcceleration
			friction = baseFriction
	else:
		#Check for targets currently inside search area
		var targets:Array = searchArea.get_overlapping_bodies()
		if !targets.is_empty():
			_on_search_body_entered(targets[0])
		#If target reached, choose new target after short delay
		if global_position.distance_to(wanderTarget) < wanderTargetDistance:
			Choose_New_Wander_Target()
		else:
			Accelerate_Toward_Point(wanderTarget, delta)
	Apply_Friction(delta)
	move_and_slide()

func Apply_Friction(delta):
	velocity = velocity.move_toward(Vector2.ZERO, friction * delta)

#Selects a target to wander to
func Choose_New_Wander_Target():
	maxSpeed = baseMaxSpeed
	acceleration = baseAcceleration
	friction = baseFriction
	var rng = RandomNumberGenerator.new()
	wanderTarget = spawnPos + Vector2(rng.randf_range(-wanderRadius, wanderRadius), rng.randf_range(-wanderRadius, wanderRadius))

#Check if target within range
func Target_In_Range(target:Vector2, radius:int):
	return global_position.distance_to(target) <= radius

#Move toward target
func Accelerate_Toward_Point(target, delta):
	var direction = global_position.direction_to(target)
	velocity = velocity.move_toward(direction * maxSpeed, acceleration * delta)

#Choose target if in range + don't already have one
func _on_search_body_entered(body):
	if chaseTarget == null:
		chaseTarget = body
		maxSpeed = baseMaxSpeed+chaseSpeedBoost
		acceleration = baseAcceleration + chaseAccelBoost
		friction = baseFriction + chaseFrictionBoost

func _on_slow_bat_disable():
	queue_free()

func _on_blood_steal_rest():
	searchArea.monitoring = false
