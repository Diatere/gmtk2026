extends CharacterBody2D

@export var maxSpeed:float = 300
@export var acceleration:float = 125
@export var friction:float = 75
@export var wanderRadius:int = 75
@export var seekRadius:int = 150
@export var chaseRadius:int = 300

@export var chaseSpeedBoost:float = 200
@export var chaseAccelBoost:float = 500
@export var chaseFrictionBoost:float = 175

@onready var searchArea = $Search
@onready var sprite = $AnimatedSprite2D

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
			#Forget target + look for new one if not
			chaseTarget = null
			searchArea.monitoring = true
			#Bonus friction application to prevent getting launched
			maxSpeed -= chaseSpeedBoost
			acceleration -= chaseAccelBoost
			friction -= chaseFrictionBoost
	else:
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
#NOTE - chaseTarget check should be redundant
func _on_search_body_entered(body):
	if Target_In_Range(body.global_position, seekRadius) && chaseTarget == null:
		chaseTarget = body
		searchArea.set_deferred("monitoring", false)
		maxSpeed += chaseSpeedBoost
		acceleration += chaseAccelBoost
		friction += chaseFrictionBoost


func _on_slow_bat_disable():
	queue_free()


func _on_blood_steal_rest():
	searchArea.monitoring = false
