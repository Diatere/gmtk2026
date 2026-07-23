extends CharacterBody2D

@export var maxSpeed = 150
@export var acceleration = 350
@export var friction = 300
@export var health = 5
@export var blood = 25
@export var damage = 3


var path:Array[Vector2]
var nextCell = 0

func _ready():
	pass

func _physics_process(delta):
	if nextCell < path.size() && !path.is_empty():
		#Move to next point
		var direction = global_position.direction_to(path[nextCell])
		velocity = velocity.move_toward(direction*maxSpeed, acceleration*delta)
		#Friction
		velocity = velocity.move_toward(Vector2.ZERO, friction*delta)
		#Check if next point is reached
		if position.distance_to(path[nextCell]) < maxSpeed/10: #Magic number
			nextCell+=1
		move_and_slide()

func Set_Path(_path):
	path = _path
