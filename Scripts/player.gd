extends CharacterBody2D

@onready var anim : AnimatedSprite2D = $AnimatedSprite2D
@export var move_speed : float = 30
var facing_direction : Vector2

func _ready():
	facing_direction = Vector2.DOWN
	
# Handle movement input and update the animation each physics frame
func _physics_process(delta: float):
	var move_input = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	
	# Only update facing when the player is actively pressing a direction
	if move_input:
		facing_direction = move_input
		
	velocity = move_input * move_speed
	move_and_slide()
	
	_animate()
	
# Select the correct animation clip based on movement state and direction
func _animate():
	var state : String = "walk" if velocity.length() > 0 else "idle"
	var direction : String
	
	# Determines dominant axis to pick horizontal or vertical animation
	if abs(facing_direction.x) > abs(facing_direction.y):
		if facing_direction.x > 0:
			direction = "right"
		else:
			direction = "left"
	else:
		if facing_direction.y > 0:
			direction = "down";
		else:
			direction = "up"
	
	var anim_name : String = state + "_" + direction
	anim.play(anim_name)
