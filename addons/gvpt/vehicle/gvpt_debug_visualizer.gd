class_name GVPTDebugVisualizer
extends Node3D
## Draws runtime suspension rays, contact normals, and tire-force vectors.

@export var show_suspension_rays: bool = true
@export var show_contact_normals: bool = true
@export var show_tire_forces: bool = true
@export_range(0.01, 2.0, 0.01) var vector_scale: float = 0.0005

var target_vehicle: GVPTVehicle
var _ray_mesh: ImmediateMesh
var _normal_mesh: ImmediateMesh
var _force_mesh: ImmediateMesh

func _ready() -> void:
	_ray_mesh = _create_line_mesh(Color(0.2, 0.8, 1.0))
	_normal_mesh = _create_line_mesh(Color(0.3, 1.0, 0.3))
	_force_mesh = _create_line_mesh(Color(1.0, 0.65, 0.15))

func attach(vehicle: GVPTVehicle) -> void:
	target_vehicle = vehicle

func _process(_delta: float) -> void:
	if target_vehicle == null:
		return
	_clear_mesh(_ray_mesh)
	_clear_mesh(_normal_mesh)
	_clear_mesh(_force_mesh)
	for wheel_data: Dictionary in target_vehicle.wheel_telemetry:
		if not bool(wheel_data.get("grounded", false)):
			continue
		var contact: Vector3 = wheel_data.get("contact_position", Vector3.ZERO)
		var mount: Vector3 = wheel_data.get("mount_position_world", contact)
		if show_suspension_rays:
			_add_line(_ray_mesh, mount, contact)
		if show_contact_normals:
			var normal: Vector3 = wheel_data.get("contact_normal", Vector3.UP)
			_add_line(_normal_mesh, contact, contact + normal * 0.5)
		if show_tire_forces:
			var tire_force: Vector3 = wheel_data.get("tire_force", Vector3.ZERO)
			_add_line(_force_mesh, contact, contact + tire_force * vector_scale)

func _create_line_mesh(line_color: Color) -> ImmediateMesh:
	var mesh := ImmediateMesh.new()
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = line_color
	instance.material_override = material
	add_child(instance)
	return mesh

func _clear_mesh(mesh: ImmediateMesh) -> void:
	mesh.clear_surfaces()
	mesh.surface_begin(Mesh.PRIMITIVE_LINES)

func _add_line(mesh: ImmediateMesh, start: Vector3, finish: Vector3) -> void:
	mesh.surface_add_vertex(to_local(start))
	mesh.surface_add_vertex(to_local(finish))

func _finish_meshes() -> void:
	for mesh: ImmediateMesh in [_ray_mesh, _normal_mesh, _force_mesh]:
		if mesh.get_surface_count() == 0:
			mesh.surface_end()
