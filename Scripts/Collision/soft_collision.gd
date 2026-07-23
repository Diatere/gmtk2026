extends Area2D

signal DealDamage(area:Area2D)

func Is_Colliding():
	var areas = get_overlapping_areas()
	return areas.size() > 0

func Get_Push_Vector():
	var areas = get_overlapping_areas()
	var pushVector = Vector2.ZERO
	if Is_Colliding():
		var area = areas[0]
		pushVector = area.global_position.direction_to(global_position)
		pushVector = pushVector.normalized()
	return pushVector

func Get_Damage(area:Area2D):
	emit_signal("DealDamage", area)
