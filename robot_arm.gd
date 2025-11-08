extends RigidBody3D

@export var motor_speed: float = 2.0

@onready var label: Label = get_tree().root.get_node("Main/UI/KeyLabel")
@onready var hinge: HingeJoint3D = get_parent().get_node("HingeJoint3D")

func _physics_process(_delta: float) -> void:
	var input_direction := Input.get_axis("ui_left", "ui_right")
	
	if input_direction != 0:
		hinge.set("motor/target_velocity", input_direction * motor_speed)
		label.text = "→" if input_direction > 0 else "←"
	else:
		hinge.set("motor/target_velocity", 0.0)
		label.text = "Press LEFT/RIGHT"
