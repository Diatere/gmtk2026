extends Node2D
#Autoloaded, transmits signals between scenes

signal SpawnWave(enemies:Array[PackedScene]) #So spawner can spawn enemies
signal WaveOver()
signal AddBlood(value:int)
