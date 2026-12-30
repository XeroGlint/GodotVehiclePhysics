extends SceneTree

var failures: int = 0

func _initialize() -> void:
	call_deferred("_run_smoke_test")

func _run_smoke_test() -> void:
	var packed_scene: PackedScene = load("res://demo/main.tscn")
	_check(packed_scene != null, "demo scene loads")
	if packed_scene == null:
		quit(1)
		return

	var demo: Node = packed_scene.instantiate()
	root.add_child(demo)
	await process_frame
	var vehicle: GVPTVehicle = demo.get_node("Vehicle") as GVPTVehicle
	_check(vehicle != null, "demo vehicle instance is GVPTVehicle")
	if vehicle == null:
		quit(1)
		return

	for _frame: int in range(120):
		await physics_frame

	_check(vehicle.wheel_telemetry.size() == 4, "demo produces telemetry for four configured wheels")
	_check(vehicle.get_node_or_null("Wheel_1_Visual") != null, "demo creates visible wheel and rim meshes")
	_check(vehicle.get_node_or_null("DamageVisualController") != null, "demo attaches damage visual controller")
	var grounded_count: int = 0
	for wheel_data: Dictionary in vehicle.wheel_telemetry:
		if bool(wheel_data.get("grounded", false)):
			grounded_count += 1
	_check(grounded_count >= 2, "vehicle establishes at least two ground contacts after settling")
	_check(vehicle.powertrain_telemetry.has("engine_rpm"), "powertrain telemetry is populated")
	_check(vehicle.vehicle_modules.size() == 1, "aerodynamics module is attached to the demo vehicle")

	var recorder: GVPTTelemetryRecorder = demo.get_node("TelemetryRecorder") as GVPTTelemetryRecorder
	recorder.output_path = "user://gvpt_smoke_test.csv"
	_check(recorder.start_recording(), "telemetry recorder opens its CSV file")
	for _frame: int in range(12):
		await physics_frame
	recorder.stop_recording()
	_check(FileAccess.file_exists("user://gvpt_smoke_test.csv"), "telemetry recorder creates its CSV output")
	if FileAccess.file_exists("user://gvpt_smoke_test.csv"):
		DirAccess.remove_absolute(ProjectSettings.globalize_path("user://gvpt_smoke_test.csv"))

	demo.queue_free()
	await process_frame
	if failures == 0:
		print("GVPT demo smoke test: all checks passed.")
	else:
		push_error("GVPT demo smoke test: %d check(s) failed." % failures)
	quit(1 if failures > 0 else 0)

func _check(condition: bool, message: String) -> void:
	if condition:
		print("PASS: " + message)
	else:
		failures += 1
		push_error("FAIL: " + message)
