extends Area2D

const bumpMult = 100 #Stops every other bump value from being absurdly big NOTE: Should be the same as enemy.finalSpeedMult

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
		pushVector.x *= rng.randf_range(0.85, 1.15)
		pushVector.y *= rng.randf_range(0.85, 1.15)
	return pushVector

func Get_Damage(area:Area2D):
	emit_signal("DealDamage", area)
