extends CharacterBody2D

@export var baseMaxSpeed = 300
@export var acceleration = 900
@export var friction = 600
@export var health = 5
@export var blood = 25
@export var damage = 1

@onready var enemyCollision = $EnemyCollision
@onready var towerCollision = $TowerCollision
@onready var slowdownCollision = $SlowdownCollision

var path:Array[Vector2]
var nextCell = 0

const enemyBumpPower = 350

func _ready():
	pass

func _physics_process(delta):
	if nextCell < path.size() && !path.is_empty():
		#Check for speed penalties
		var maxSpeed = baseMaxSpeed
		for area in slowdownCollision.get_overlapping_areas():
			maxSpeed *= area.Get_Slow()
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
			velocity += towerCollision.Get_Push_Vector()*delta*10000
		move_and_slide()

func Set_Path(_path):
	path = _path

func _on_tower_collision_deal_damage(area):
	area.Hit(damage)
