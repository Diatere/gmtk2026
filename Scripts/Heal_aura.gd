extends Area2D

@export var healStrength = 2

func _on_heal_timer_timeout():
	var areas = get_overlapping_areas()
	for area in areas:
		area.Hit(-healStrength)
