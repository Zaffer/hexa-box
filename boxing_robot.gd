extends RigidBody3D

@export var motor_speed: float = 2.0
@export var punch_speed: float = 5.0

@onready var label: Label = get_tree().root.get_node("Main/UI/KeyLabel")
@onready var left_shoulder: HingeJoint3D = get_parent().get_node("LeftShoulder")
@onready var right_shoulder: HingeJoint3D = get_parent().get_node("RightShoulder")
@onready var left_elbow: HingeJoint3D = get_parent().get_node("LeftElbow")
@onready var right_elbow: HingeJoint3D = get_parent().get_node("RightElbow")

func _physics_process(_delta: float) -> void:
	# Check for punch triggers
	var left_trigger := Input.get_joy_axis(0, JOY_AXIS_TRIGGER_LEFT)
	var right_trigger := Input.get_joy_axis(0, JOY_AXIS_TRIGGER_RIGHT)
	var punching_left := left_trigger > 0.5
	var punching_right := right_trigger > 0.5
	
	# Left shoulder - Q/A keys or Left Stick vertical (unless punching)
	var left_shoulder_input := 0.0
	if punching_left:
		left_shoulder_input = -1.0  # Raise shoulder when punching
	elif Input.is_key_pressed(KEY_Q):
		left_shoulder_input = 1.0
	elif Input.is_key_pressed(KEY_A):
		left_shoulder_input = -1.0
	else:
		left_shoulder_input = -Input.get_joy_axis(0, JOY_AXIS_LEFT_Y)
	
	# Right shoulder - E/D keys or Right Stick vertical (unless punching)
	var right_shoulder_input := 0.0
	if punching_right:
		right_shoulder_input = 1.0  # Raise shoulder when punching
	elif Input.is_key_pressed(KEY_E):
		right_shoulder_input = 1.0
	elif Input.is_key_pressed(KEY_D):
		right_shoulder_input = -1.0
	else:
		right_shoulder_input = -Input.get_joy_axis(0, JOY_AXIS_RIGHT_Y)
	
	# Left elbow - W/S keys or Left Stick horizontal (unless punching)
	var left_elbow_input := 0.0
	if punching_left:
		left_elbow_input = 1.0  # Extend elbow when punching
	elif Input.is_key_pressed(KEY_W):
		left_elbow_input = -1.0
	elif Input.is_key_pressed(KEY_S):
		left_elbow_input = 1.0
	else:
		left_elbow_input = Input.get_joy_axis(0, JOY_AXIS_LEFT_X)
	
	# Right elbow - R/F keys or Right Stick horizontal (unless punching)
	var right_elbow_input := 0.0
	if punching_right:
		right_elbow_input = -1.0  # Extend elbow when punching
	elif Input.is_key_pressed(KEY_R):
		right_elbow_input = -1.0
	elif Input.is_key_pressed(KEY_F):
		right_elbow_input = 1.0
	else:
		right_elbow_input = -Input.get_joy_axis(0, JOY_AXIS_RIGHT_X)
	
	# Apply deadzone
	if abs(left_shoulder_input) < 0.1:
		left_shoulder_input = 0.0
	if abs(right_shoulder_input) < 0.1:
		right_shoulder_input = 0.0
	if abs(left_elbow_input) < 0.1:
		left_elbow_input = 0.0
	if abs(right_elbow_input) < 0.1:
		right_elbow_input = 0.0
	
	# Use punch speed when punching, normal speed otherwise
	var left_speed := punch_speed if punching_left else motor_speed
	var right_speed := punch_speed if punching_right else motor_speed
	
	left_shoulder.set("motor/target_velocity", left_shoulder_input * left_speed)
	right_shoulder.set("motor/target_velocity", right_shoulder_input * left_speed)
	left_elbow.set("motor/target_velocity", left_elbow_input * left_speed)
	right_elbow.set("motor/target_velocity", right_elbow_input * right_speed)
	
	# Update label
	var status := ""
	if punching_left:
		status += "LEFT PUNCH! "
	elif left_shoulder_input != 0 or left_elbow_input != 0:
		status += "L "
	if punching_right:
		status += "RIGHT PUNCH!"
	elif right_shoulder_input != 0 or right_elbow_input != 0:
		status += "R "
	
	label.text = status if status != "" else "Triggers=PUNCH, Sticks/Keys=Manual"
