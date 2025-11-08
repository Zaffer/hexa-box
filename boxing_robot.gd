extends RigidBody3D

@export var motor_speed: float = 2.0
@export var punch_speed: float = 15.0
@export var retract_speed: float = 10.0
@export var punch_extension_time: float = 0.15

@onready var label: Label = get_tree().root.get_node("Main/UI/KeyLabel")
@onready var left_shoulder: HingeJoint3D = get_parent().get_node("LeftShoulder")
@onready var right_shoulder: HingeJoint3D = get_parent().get_node("RightShoulder")
@onready var left_elbow: HingeJoint3D = get_parent().get_node("LeftElbow")
@onready var right_elbow: HingeJoint3D = get_parent().get_node("RightElbow")

var left_punch_timer: float = 0.0
var right_punch_timer: float = 0.0
var left_punching: bool = false
var right_punching: bool = false

func _physics_process(delta: float) -> void:
	# Check for punch triggers
	var left_trigger := Input.get_joy_axis(0, JOY_AXIS_TRIGGER_LEFT)
	var right_trigger := Input.get_joy_axis(0, JOY_AXIS_TRIGGER_RIGHT)
	
	# Start punches on trigger press
	if left_trigger > 0.5 and not left_punching:
		left_punching = true
		left_punch_timer = 0.0
	if right_trigger > 0.5 and not right_punching:
		right_punching = true
		right_punch_timer = 0.0
	
	# Update punch timers
	if left_punching:
		left_punch_timer += delta
		if left_punch_timer > punch_extension_time * 2.0:  # Extend + retract time
			left_punching = false
			left_punch_timer = 0.0
	
	if right_punching:
		right_punch_timer += delta
		if right_punch_timer > punch_extension_time * 2.0:
			right_punching = false
			right_punch_timer = 0.0
	
	# Left shoulder and elbow
	var left_shoulder_input := 0.0
	var left_elbow_input := 0.0
	
	if left_punching:
		if left_punch_timer < punch_extension_time:
			# Extend phase - throw the punch
			left_shoulder_input = 0.3
			left_elbow_input = -1.0
		else:
			# Retract phase - pull it back to boxing stance
			left_shoulder_input = -0.3
			left_elbow_input = 1.0
	elif Input.is_key_pressed(KEY_Q):
		left_shoulder_input = 1.0
	elif Input.is_key_pressed(KEY_A):
		left_shoulder_input = -1.0
	else:
		left_shoulder_input = -Input.get_joy_axis(0, JOY_AXIS_LEFT_Y)
	
	if not left_punching:
		if Input.is_key_pressed(KEY_W):
			left_elbow_input = -1.0
		elif Input.is_key_pressed(KEY_S):
			left_elbow_input = 1.0
		else:
			left_elbow_input = Input.get_joy_axis(0, JOY_AXIS_LEFT_X)
	
	# Right shoulder and elbow
	var right_shoulder_input := 0.0
	var right_elbow_input := 0.0
	
	if right_punching:
		if right_punch_timer < punch_extension_time:
			# Extend phase - throw the punch
			right_shoulder_input = 0.3
			right_elbow_input = -1.0
		else:
			# Retract phase - pull it back to boxing stance
			right_shoulder_input = -0.3
			right_elbow_input = 1.0
	elif Input.is_key_pressed(KEY_E):
		right_shoulder_input = 1.0
	elif Input.is_key_pressed(KEY_D):
		right_shoulder_input = -1.0
	else:
		right_shoulder_input = -Input.get_joy_axis(0, JOY_AXIS_RIGHT_Y)
	
	if not right_punching:
		if Input.is_key_pressed(KEY_R):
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
	
	# Use punch/retract speeds when punching, normal speed otherwise
	var left_speed := motor_speed
	var right_speed := motor_speed
	
	if left_punching:
		if left_punch_timer < punch_extension_time:
			left_speed = punch_speed
		else:
			left_speed = retract_speed
	
	if right_punching:
		if right_punch_timer < punch_extension_time:
			right_speed = punch_speed
		else:
			right_speed = retract_speed
	
	left_shoulder.set("motor/target_velocity", left_shoulder_input * left_speed)
	right_shoulder.set("motor/target_velocity", right_shoulder_input * right_speed)
	left_elbow.set("motor/target_velocity", left_elbow_input * left_speed)
	right_elbow.set("motor/target_velocity", right_elbow_input * right_speed)
	
	# Update label
	var status := ""
	if left_punching:
		status += "LEFT PUNCH! "
	elif left_shoulder_input != 0 or left_elbow_input != 0:
		status += "L "
	if right_punching:
		status += "RIGHT PUNCH!"
	elif right_shoulder_input != 0 or right_elbow_input != 0:
		status += "R "
	
	label.text = status if status != "" else "Triggers=PUNCH, Sticks/Keys=Manual"
