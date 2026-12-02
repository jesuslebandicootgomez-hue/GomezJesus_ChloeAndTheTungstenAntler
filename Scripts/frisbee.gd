extends RigidBody3D

## Allows for character to pick up and hold the frisbee
func _on_area_3d_body_entered(body):
	
	if body.name != "Chloe":
		return
	
	body.has_frisbee = true
	
	body.reticle_manager.show_frisbee()
	
	linear_velocity = Vector3.ZERO
	angular_velocity = Vector3.ZERO
	
	visible = false
	
	print("Frisbee Picked Up")
