class_name GVPTTelemetryRecorder
extends Node
## Records selected vehicle telemetry to a CSV file under user://.

@export var output_path: String = "user://gvpt_telemetry.csv"
@export_range(0.02, 2.0, 0.01) var sample_interval: float = 0.1

var target_vehicle: GVPTVehicle
var is_recording: bool = false
var _sample_timer: float = 0.0
var _recording_start_msec: int = 0
var _file: FileAccess

func attach(vehicle: GVPTVehicle) -> void:
	target_vehicle = vehicle

func start_recording() -> bool:
	if is_recording:
		stop_recording()
	if target_vehicle == null:
		push_warning("GVPT telemetry recorder: attach a vehicle before recording.")
		return false
	_file = FileAccess.open(output_path, FileAccess.WRITE)
	if _file == null:
		push_error("GVPT telemetry recorder could not open: " + output_path)
		return false
	_file.store_line("time_seconds,speed_mps,engine_rpm,engine_temperature_c,turbo_spool,gear,engine_torque_nm,wheel_torque_nm,front_left_slip,front_right_slip,rear_left_slip,rear_right_slip")
	_sample_timer = 0.0
	_recording_start_msec = Time.get_ticks_msec()
	is_recording = true
	return true

func stop_recording() -> void:
	is_recording = false
	if _file != null:
		_file.flush()
		_file.close()
		_file = null

func _exit_tree() -> void:
	stop_recording()

func _physics_process(delta: float) -> void:
	if not is_recording or target_vehicle == null or _file == null:
		return
	_sample_timer += delta
	if _sample_timer < maxf(sample_interval, 0.02):
		return
	_sample_timer = 0.0
	var powertrain: Dictionary = target_vehicle.powertrain_telemetry
	var slips: PackedStringArray = ["", "", "", ""]
	for index: int in range(mini(target_vehicle.wheel_telemetry.size(), 4)):
		slips[index] = str(target_vehicle.wheel_telemetry[index].get("longitudinal_slip_ratio", 0.0))
	var elapsed: float = float(Time.get_ticks_msec() - _recording_start_msec) / 1000.0
	var values: PackedStringArray = [
		str(elapsed),
		str(powertrain.get("vehicle_speed_mps", 0.0)),
		str(powertrain.get("engine_rpm", 0.0)),
		str(powertrain.get("engine_temperature_c", 0.0)),
		str(powertrain.get("turbo_spool", 0.0)),
		str(powertrain.get("gear_index", 1)),
		str(powertrain.get("engine_torque_nm", 0.0)),
		str(powertrain.get("wheel_torque_nm", 0.0)),
		slips[0], slips[1], slips[2], slips[3]
	]
	_file.store_line(",".join(values))
