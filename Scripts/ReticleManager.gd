extends CanvasLayer

@onready var paw_reticle = $PawReticle
@onready var frisbee_reticle = $FrisbeeReticle

func _ready():
	paw_reticle.visible = false
	frisbee_reticle.visible = true

func show_paw():
	paw_reticle.visible = true
	frisbee_reticle.visible = false

func show_frisbee():
	paw_reticle.visible = false
	frisbee_reticle.visible = true
