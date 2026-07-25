extends Area2D

@export var cooldown:float = 1
@export var projectile:PackedScene

@onready var timer = $Timer

signal Fired

func _process(_delta):
	#If not in cooldown, search for targets
	if timer.is_stopped() && monitoring:
		var targets = get_overlapping_bodies()
		if targets.size() > 0:
			Fire(targets[0].global_position)

# Summons a projectile to be fired at the target, then start cooldown
func Fire(target:Vector2):
	var toFire = projectile.instantiate()
	add_child(toFire)
	toFire.Fire(global_position, target)
	timer.start(cooldown)
	emit_signal("Fired")

func _on_archer_disable():
	set_deferred("monitoring", false)
