extends Area2D

@onready var timer = $Timer

@export var remainingBlood = 50

signal rest

func Drain():
	SignalBus.emit_signal("AddBlood", 1)
	remainingBlood -= 1
	if remainingBlood <= 0:
		set_deferred("monitoring", false)
		emit_signal("rest")
	timer.start(0.05)

func _on_body_entered(_body):
	if timer.is_stopped():
		Drain()
