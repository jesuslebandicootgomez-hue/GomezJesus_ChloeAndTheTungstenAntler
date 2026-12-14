# ProtoController v1.0 by Brackeys
# CC0 License
# Intended for rapid prototyping of first-person games.
# Happy prototyping!
class_name ProtoController
extends CharacterBody3D

var has_frisbee = false

@onready var frisbee = $"../Frisbee"
@onready var dog_statue = $"../Dog Statue"
@onready var frisbee_throw_sound = $FrisbeeThrowSound

##Reticle Association
@onready var reticle_manager = $"..//CanvasLayer"

## Can we move around?
@export var can_move : bool = true
## Are we affected by gravity?
@export var has_gravity : bool = true
## Can we press to jump?
@export var can_jump : bool = true
## Can we hold to run?
@export var can_sprint : bool = false
## Can we press to enter freefly mode (noclip)?
@export var can_freefly : bool = false

@export_group("Speeds")
## Look around rotation speed.
@export var look_speed : float = 0.002
## Normal speed.
@export var base_speed : float = 7.0
## Speed of jump.
@export var jump_velocity : float = 10

#		These variable gives jump boost a toggle and timer
var jump_boost_active : bool = false
var jump_boost_amount : float = 5.0 # how much extra jump height
var jump_boost_timer : float = 0.0
var jump_boost_duration : float = 5.0 # seconds of boosted jumping
#						End Variable

## How fast do we run?
@export var sprint_speed : float = 10.0
## How fast do we freefly?
@export var freefly_speed : float = 25.0

@export_group("Input Actions")
## Name of Input Action to move Left.
@export var input_left : String = "ui_left"
## Name of Input Action to move Right.
@export var input_right : String = "ui_right"
## Name of Input Action to move Forward.
@export var input_forward : String = "ui_up"
## Name of Input Action to move Backward.
@export var input_back : String = "ui_down"
## Name of Input Action to Jump.
@export var input_jump : String = "ui_accept"
## Name of Input Action to Sprint.
@export var input_sprint : String = "sprint"
## Name of Input Action to toggle freefly mode.
@export var input_freefly : String = "freefly"

var mouse_captured : bool = false
var look_rotation : Vector2
var move_speed : float = 0.0
var freeflying : bool = false

## IMPORTANT REFERENCES
@onready var head: Node3D = $Head
@onready var collider: CollisionShape3D = $Collider

func _ready() -> void:
	check_input_mappings()
	look_rotation.y = rotation.y
	look_rotation.x = head.rotation.x
	
	reticle_manager.show_paw()

func _unhandled_input(event: InputEvent) -> void:
	# Mouse capturing
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		capture_mouse()
	if Input.is_key_pressed(KEY_ESCAPE):
		release_mouse()
	
	# Look around
	if mouse_captured and event is InputEventMouseMotion:
		rotate_look(event.relative)
	
	# Toggle freefly mode
	if can_freefly and Input.is_action_just_pressed(input_freefly):
		if not freeflying:
			enable_freefly()
		else:
			disable_freefly()

func _physics_process(delta: float) -> void:
	# If freeflying, handle freefly and nothing else
	if can_freefly and freeflying:
		var input_dir := Input.get_vector(input_left, input_right, input_forward, input_back)
		var motion := (head.global_basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
		motion *= freefly_speed * delta
		move_and_collide(motion)
		return
	#Temporary Boost
	if jump_boost_active:
		jump_boost_timer -= delta
		if jump_boost_timer <= 0.0:
			jump_boost_active = false
	#End Boost
	# Apply gravity to velocity
	if has_gravity:
		if not is_on_floor():
			velocity += get_gravity() * delta

	# Apply jumping
		#Original Code
		#			if can_jump:
		#				if Input.is_action_just_pressed(input_jump) and is_on_floor():
		#					velocity.y = jump_velocity
	if can_jump:
		if Input.is_action_just_pressed(input_jump) and is_on_floor():
			var final_jump = jump_velocity
			if jump_boost_active:
				final_jump += jump_boost_amount
			velocity.y = final_jump

	# Modify speed based on sprinting
	if can_sprint and Input.is_action_pressed(input_sprint):
			move_speed = sprint_speed
	else:
		move_speed = base_speed

	# Apply desired movement to velocity
	if can_move:
		var input_dir := Input.get_vector(input_left, input_right, input_forward, input_back)
		var move_dir := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
		if move_dir:
			velocity.x = move_dir.x * move_speed
			velocity.z = move_dir.z * move_speed
		else:
			velocity.x = move_toward(velocity.x, 0, move_speed)
			velocity.z = move_toward(velocity.z, 0, move_speed)
	else:
		velocity.x = 0
		velocity.y = 0
	
	if Input.is_action_just_pressed("throw_frisbee"):
		throw_frisbee()
		
	# Use velocity to actually move
	move_and_slide()


## Rotate us to look around.
## Base of controller rotates around y (left/right). Head rotates around x (up/down).
## Modifies look_rotation based on rot_input, then resets basis and rotates by look_rotation.
func rotate_look(rot_input : Vector2):
	look_rotation.x -= rot_input.y * look_speed
	look_rotation.x = clamp(look_rotation.x, deg_to_rad(-85), deg_to_rad(85))
	look_rotation.y -= rot_input.x * look_speed
	transform.basis = Basis()
	rotate_y(look_rotation.y)
	head.transform.basis = Basis()
	head.rotate_x(look_rotation.x)


func enable_freefly():
	collider.disabled = true
	freeflying = true
	velocity = Vector3.ZERO

func disable_freefly():
	collider.disabled = false
	freeflying = false


func capture_mouse():
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	mouse_captured = true


func release_mouse():
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	mouse_captured = false


## Checks if some Input Actions haven't been created.
## Disables functionality accordingly.
func check_input_mappings():
	if can_move and not InputMap.has_action(input_left):
		push_error("Movement disabled. No InputAction found for input_left: " + input_left)
		can_move = false
	if can_move and not InputMap.has_action(input_right):
		push_error("Movement disabled. No InputAction found for input_right: " + input_right)
		can_move = false
	if can_move and not InputMap.has_action(input_forward):
		push_error("Movement disabled. No InputAction found for input_forward: " + input_forward)
		can_move = false
	if can_move and not InputMap.has_action(input_back):
		push_error("Movement disabled. No InputAction found for input_back: " + input_back)
		can_move = false
	if can_jump and not InputMap.has_action(input_jump):
		push_error("Jumping disabled. No InputAction found for input_jump: " + input_jump)
		can_jump = false
	if can_sprint and not InputMap.has_action(input_sprint):
		push_error("Sprinting disabled. No InputAction found for input_sprint: " + input_sprint)
		can_sprint = false
	if can_freefly and not InputMap.has_action(input_freefly):
		push_error("Freefly disabled. No InputAction found for input_freefly: " + input_freefly)
		can_freefly = false

##Allows for jump boost to be associated with an event/action
func activate_jump_boost():
	jump_boost_active = true
	jump_boost_timer = jump_boost_duration

##throw frisbee
func throw_frisbee():
	
	frisbee.visible = true
	
	if not has_frisbee:
		return
	
	has_frisbee = false
	
	frisbee_throw_sound.play()
	
	reticle_manager.show_paw()
	
	frisbee.visible = true
	
	frisbee.global_position = head.global_position + (-head.global_basis.z * 1.5) + Vector3(0, -0.5, 0)
	
	var throw_direction = -head.global_basis.z
	throw_direction.y = 0.25
	throw_direction = throw_direction.normalized()
	
	frisbee.linear_velocity = throw_direction * 20.0
	
	frisbee.gravity_scale = .6
	
	print("Frisbee Thrown!")
	
	start_frisbee_return_timer()

##frisbee returns to dog statue
func start_frisbee_return_timer():
	
	await get_tree().create_timer(10.0).timeout
	
	if has_frisbee:
		return
	
	frisbee.linear_velocity = Vector3.ZERO
	frisbee.angular_velocity = Vector3.ZERO
	
	frisbee.global_position = dog_statue.global_position + Vector3(0, 0.5, 0)
	
	print("Frisbee Returned")
