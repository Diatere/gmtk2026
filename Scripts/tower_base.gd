extends Area2D

@onready var hitEffectTimer = $HitEffect_Timer
@onready var healthBar = $HealthBar
@onready var sprite = $Sprite2D
@onready var collision = $CollisionShape2D

@export var destructable = true
@export var persistent = false #Only give this to castle - I should've made it an inherited scene imstead
@export var maxHealPercent:float = noHealCap
@export var maxHealth = 10
@export var healMult:float = 1
@export var bumpPower = 1

var healCap
var health

const noHealCap:float = -1
const destroyedSpriteRegion:Rect2 = Rect2(224, 160, 32, 32)

signal Disable

# Called when the node enters the scene tree for the first time.
func _ready():
	SignalBus.WaveOver.connect(Wave_Over)
	
	health = maxHealth
	healthBar.max_value = maxHealth
	Reset_Heal_Cap()
	
	if !destructable:
		healthBar.visible = false
	else:
		Update_Health_Bar()

#Disables all functions and displays destroyed sprite
func Die():
	sprite.region_rect = destroyedSpriteRegion
	healthBar.visible = false
	collision.set_deferred("disabled", true)
	emit_signal("Disable")
	#End game if castle
	if persistent:
		SignalBus.GameOver.emit()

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
		#Ensure health doesn't go over max (when healing)
		if damage < 0:
			health = min(health, maxHealth, healCap)
		#Start timer to reset colour
		if hitEffectTimer.is_stopped():
			hitEffectTimer.start()
		#Die if out of health
		if health <= 0:
			Die()
		#Update health bar
		Update_Health_Bar()

func Update_Health_Bar():
	healthBar.value = health
	if persistent:
		SignalBus.CastleHit.emit(health)

func _on_area_entered(area):
	if destructable:
		area.Get_Damage(self)

func _on_hit_effect_timer_timeout():
	#do something
	pass

func Wave_Over(_ignore):
	if !persistent:
		queue_free()
	else:
		Reset_Heal_Cap()

#Limit how much can be healed each round
func Reset_Heal_Cap():
	if maxHealPercent != noHealCap:
		healCap = min(maxHealth, health + maxHealth*maxHealPercent)
	else:
		healCap = maxHealth
