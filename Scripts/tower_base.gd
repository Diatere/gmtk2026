extends Area2D

@onready var hitEffectTimer = $HitEffect_Timer
@onready var healthLabel = $HealthLabel

@export var destructable = true
@export var health = 100

const baseColour:Color = Color.WHITE
const hitColour:Color = Color(Color.RED, 0.75)

# Called when the node enters the scene tree for the first time.
func _ready():
	if !destructable:
		healthLabel.visible = false
	else:
		Update_Health_Label()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass

func Die():
	queue_free()

func Hit(damage:int):
	modulate = hitColour
	if hitEffectTimer.is_stopped():
		hitEffectTimer.start()
	health-=damage
	if health <= 0:
		Die()
	Update_Health_Label()

func Update_Health_Label():
	healthLabel.text = str(health)

func _on_area_entered(area):
	if destructable:
		area.Get_Damage(self)

func _on_hit_effect_timer_timeout():
	modulate = baseColour
