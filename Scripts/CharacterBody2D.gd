extends CharacterBody2D

var maxSpeed = 150
var acceleration = 350
var friction = 300
var path:Array[Vector2]
var nextCell = 0

func _physics_process(delta):
	if nextCell <= path.size() && !path.is_empty():
		#Move to next point
		var direction = global_position.direction_to(path[nextCell])
		velocity = velocity.move_toward(direction*maxSpeed, acceleration*delta)
		#Friction
		velocity = velocity.move_toward(Vector2.ZERO, friction*delta)
		#Check if next point is reached
		if position.distance_to(path[nextCell]) < maxSpeed/10:
			nextCell+=1
		move_and_slide()
		if Input.is_action_just_pressed("ui_right"):
			nextCell+=1

func _on_tile_map_path_made(_path):
	path = _path
