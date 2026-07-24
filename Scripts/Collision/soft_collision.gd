extends Area2D

@export var bumpPower = 1
@export var bumpRand:float = 0.25

const bumpMult = 500 #Stops every other bump value from being absurdly big

signal DealDamage(area:Area2D)

func Is_Colliding():
	var areas = get_overlapping_areas()
	return areas.size() > 0

func Get_Push_Vector():
	var areas = get_overlapping_areas()
	var pushVector = Vector2.ZERO
	if Is_Colliding():
		#Get the first area colliding with
		var area = areas[0]
		#Calculate push vector
		pushVector = area.global_position.direction_to(global_position)
		pushVector = pushVector.normalized()*area.bumpPower*bumpMult
		#Apply slight randomisation
		var rng = RandomNumberGenerator.new()
		pushVector.x *= rng.randf_range(1-bumpRand, 1+bumpRand)
		pushVector.y *= rng.randf_range(1-bumpRand, 1+bumpRand)
	return pushVector

func Get_Damage(area:Area2D):
	emit_signal("DealDamage", area)
