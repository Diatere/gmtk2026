extends Area2D

@onready var timer = $HealTimer
@onready var collision = $CollisionShape2D

@export var healStrength = 2

func _on_heal_timer_timeout():
	var areas = get_overlapping_areas()
	for area in areas:
		area.Hit(-healStrength)

func _on_heal_disable():
	queue_free()
