extends Node3D
## W/S = throttle/brake, A/D = steering, Space = handbrake.
## E/Q = shift up/down, R = reverse, N = neutral.
@onready var vehicle: GVPTVehicle = $Vehicle

func _ready() -> void:
	_create_test_wheels()
	_setup_surface_profiles()

func _process(_delta: float) -> void:
	vehicle.throttle_input = 1.0 if Input.is_key_pressed(KEY_W) else 0.0
	vehicle.brake_input = 1.0 if Input.is_key_pressed(KEY_S) else 0.0
	vehicle.steering_input = (1.0 if Input.is_key_pressed(KEY_D) else 0.0) - (1.0 if Input.is_key_pressed(KEY_A) else 0.0)
	vehicle.handbrake_input = 1.0 if Input.is_key_pressed(KEY_SPACE) else 0.0

func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	match event.keycode:
		KEY_E:
			vehicle.shift_up()
		KEY_Q:
			vehicle.shift_down()
		KEY_R:
			vehicle.select_reverse()
		KEY_N:
			vehicle.select_neutral()

func _create_test_wheels() -> void:
	var positions: Array[Vector3] = [
		Vector3(-0.85, -0.15, -1.25),
		Vector3(0.85, -0.15, -1.25),
		Vector3(-0.85, -0.15, 1.25),
		Vector3(0.85, -0.15, 1.25)
	]
	for index: int in range(positions.size()):
		var wheel: GVPTWheelConfig = GVPTWheelConfig.new()
		wheel.name = StringName("Wheel_%d" % (index + 1))
		wheel.mount_position = positions[index]
		wheel.radius = 0.35
		wheel.suspension_rest_length = 0.45
		wheel.suspension_travel = 0.2
		wheel.spring_rate = 30000.0
		wheel.compression_damping = 3500.0
		wheel.rebound_damping = 4500.0
		wheel.can_steer = index < 2
		wheel.drive_group = &"front" if index < 2 else &"rear"
		wheel.drive_weight = 1.0 if index >= 2 else 0.0
		vehicle.wheel_configs.append(wheel)

func _setup_surface_profiles() -> void:
	# The demo floor is tagged as asphalt. Add other profiles to the vehicle
	# so the same setup can be reused by gravel, dirt, or ice colliders.
	var asphalt: GVPTSurfaceProfile = GVPTSurfaceProfile.new()
	asphalt.surface_id = &"asphalt"
	asphalt.longitudinal_grip_multiplier = 1.0
	asphalt.lateral_grip_multiplier = 1.0

	var gravel: GVPTSurfaceProfile = GVPTSurfaceProfile.new()
	gravel.surface_id = &"gravel"
	gravel.longitudinal_grip_multiplier = 0.65
	gravel.lateral_grip_multiplier = 0.7

	var ice: GVPTSurfaceProfile = GVPTSurfaceProfile.new()
	ice.surface_id = &"ice"
	ice.longitudinal_grip_multiplier = 0.12
	ice.lateral_grip_multiplier = 0.1

	vehicle.surface_profiles = [asphalt, gravel, ice]
	$Ground.set_meta(&"gvpt_surface_id", &"asphalt")
