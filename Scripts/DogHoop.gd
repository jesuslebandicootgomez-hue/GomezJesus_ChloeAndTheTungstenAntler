extends CSGCombiner3D

@export var hoop_message = "Hoop Complete!"

@onready var fireworks = $FireworksAndConfetti

var completed = false

func _on_area_3d_body_entered(body):
	if completed:
		return
	
	if body.is_in_group("frisbee"):
		
		completed = true
		
		print("FRISBEE DETECTED")
		
		fireworks.play()
		
		print(hoop_message)
	
	print("AREA DETECTED")
	print(body.name)
