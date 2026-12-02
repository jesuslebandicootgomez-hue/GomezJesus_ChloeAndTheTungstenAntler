extends Area3D

func _on_body_entered(body):
	if body is ProtoController:
		body.activate_jump_boost()
