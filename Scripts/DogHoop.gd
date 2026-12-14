extends CSGCombiner3D

@export var hoop_message = "Hoop Complete!"
@onready var fireworks = $FireworksAndConfetti
@onready var training_barrier = $"../Training Barrier"

var completed = false

func _on_area_3d_body_entered(body):
	if completed:
		return
	
	if body.is_in_group("frisbee"):
		
		completed = true
		
		print("FRISBEE DETECTED")
		
		fireworks.play()
		
		training_barrier.queue_free()
		
		print(hoop_message)
	
	print("AREA DETECTED")
	print(body.name)
