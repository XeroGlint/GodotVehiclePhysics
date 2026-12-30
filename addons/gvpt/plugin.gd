@tool
extends EditorPlugin

const VEHICLE_SCRIPT := preload("res://addons/gvpt/vehicle/gvpt_vehicle.gd")

func _enter_tree() -> void:
	# The plugin currently provides the addon entry point.
	# Custom inspectors and editor tools will be registered in later milestones.
	pass

func _exit_tree() -> void:
	# Keep teardown explicit as editor functionality is added.
	pass
