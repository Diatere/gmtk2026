extends Area2D

@onready var hitEffectTimer = $HitEffect_Timer
@onready var healthLabel = $HealthLabel
@onready var sprite = $Sprite2D

@export var destructable = true
@export var persistent = false
@export var maxHealPercent:float = noHealCap
@export var maxHealth = 10
@export var healMult:float = 1
@export var bumpPower = 1

var healCap
var health
var baseColour:Color = Color(Color.WHITE) #Seems to default to white always

const hitColour:Color = Color(Color.RED, 0.75)
const healColour:Color = Color(Color.GREEN, 0.75)
const noHealCap:float = -1

# Called when the node enters the scene tree for the first time.
func _ready():
	SignalBus.WaveOver.connect(Wave_Over)
	
	health = maxHealth
	Reset_Heal_Cap()
	
	if !destructable:
		healthLabel.visible = false
	else:
		Update_Health_Label()

func Die():
	queue_free()

#Used for hurting (or healing) towers
	#Do negative damage to heal
func Hit(damage:int):
	#Skip function if damage is 0, or trying to heal when at max health, OR when indestructable
	if (damage != 0 or !(health == maxHealth and damage < 0)) and destructable:
		#Calculate damage, applying healmult when relevant
		if damage < 0:
			@warning_ignore("narrowing_conversion")
			damage*=healMult
		health-=damage
		#Set colour & ensure health doesn't go over max (when healing)
		if damage > 0:
			sprite.self_modulate = hitColour
		elif damage < 0:
			health = min(health, maxHealth, healCap)
			sprite.self_modulate = healColour
		#Start timer to reset colour
		if hitEffectTimer.is_stopped():
			hitEffectTimer.start()
		#Die if out of health
		if health <= 0:
			Die()
		#Update label
		Update_Health_Label()

func Update_Health_Label():
	healthLabel.text = str(health)

func _on_area_entered(area):
	if destructable:
		area.Get_Damage(self)

func _on_hit_effect_timer_timeout():
	sprite.self_modulate = baseColour

func Wave_Over(_ignore):
	if !persistent:
		Die()
	else:
		Reset_Heal_Cap()

#Limit how much can be healed each round
func Reset_Heal_Cap():
	if maxHealPercent != noHealCap:
		healCap = min(maxHealth, health + maxHealth*maxHealPercent)
	else:
		healCap = maxHealth
