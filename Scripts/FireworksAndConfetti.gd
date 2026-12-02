extends Node3D

@onready var yellow_fireworks = $YellowFireworks
@onready var white_fireworks = $WhiteFireworks
@onready var gold_fireworks = $GoldFireworks

func play():
	yellow_fireworks.restart()
	white_fireworks.restart()
	gold_fireworks.restart()
	
	yellow_fireworks.emitting = true
	white_fireworks.emitting = true
	gold_fireworks.emitting = true
	
	await get_tree().create_timer(1.0).timeout
	
	yellow_fireworks.restart()
	white_fireworks.restart()
	gold_fireworks.restart()
	
	await get_tree().create_timer(2.0).timeout
	
	yellow_fireworks.restart()
	white_fireworks.restart()
	gold_fireworks.restart()
