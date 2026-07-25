extends CharacterBody2D

@export var speed:float = 300
@export var damage:float = 1
@export var pierce:float = 1
@export var lifeSpan:float = 300

var moveVelocity:Vector2 = Vector2.ZERO

const speedMult = 100

func _physics_process(delta):
	#Wait until target set
	if moveVelocity!= Vector2.ZERO:
		#Move
		velocity = moveVelocity*delta*speed*speedMult
		move_and_slide()
		#Calculate remaining range
		lifeSpan-=delta*speed
		if lifeSpan <= 0:
			Die()

func Fire(start:Vector2, target:Vector2):
	global_position = start
	moveVelocity = start.direction_to(target)
	rotation = moveVelocity.angle()

#copied directly from a different project i worked on balling balling baller
func normalize_target(start, end):
	#Normalizes target based on spawn position
	#/note Can probably do this neater + should be named more accurately
	end.x -= start.x
	end.y -= start.y
	return end * 9999


func _on_enemy_collision_body_entered(body):
	body.Hit(damage)
	pierce -= 1
	if pierce <= 0:
		Die()

func Die():
	queue_free()
