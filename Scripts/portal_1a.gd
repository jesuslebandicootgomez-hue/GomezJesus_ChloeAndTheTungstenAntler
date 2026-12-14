extends Area3D

@export var connect_portal_1a: Area3D

func teleport_player(body):
	var destination = connect_portal_1a.global_transform.origin
	body.global_transform.origin = destination


func _on_body_entered(body):
	if body.name == "Chloe":
		$TeleportSound.play()
		$FireworksAndConfetti.play()
		teleport_player(body)
		
