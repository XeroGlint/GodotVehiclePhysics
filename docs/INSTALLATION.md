# Installation

GVPT is an early-development addon for Godot 4.8. You can either open the repository as a demo project or install the addon into an existing project.

## Option A: Open the complete demo project

1. Download the ZIP for the `feature/wheel-rotational-dynamics` branch from GitHub.
2. Extract the ZIP to a normal folder.
3. Open Godot 4.8.
4. In the Project Manager, choose **Import**.
5. Select the extracted repository's `project.godot` file.
6. Import and open the project.
7. Run the project (F6 runs the current scene; F5 runs the configured main scene if one is set). To run the demo directly, open `demo/main.tscn` and press **F6**.

Demo controls:
- W / S: throttle / service brake
- A / D: steering
- Space: handbrake
- E / Q: shift up / down
- R: reverse
- N: neutral
- F1/F2/F3: toggle ABS/TCS/ESC
- F4/F5: start/stop CSV telemetry recording
- F6: toggle physics debug visualization
- F7: toggle torque vectoring
- F8: toggle automatic/manual transmission
- C: clutch pedal
- 1-6: apply sample damage (6 = body); H: repair all components

## Vehicle presets

The repository includes starter presets under `examples/presets/`: `GVPTCompactFwdPreset`, `GVPTSportsRwdPreset`, and `GVPTRallyAwdPreset`. To use them in another project, copy the `examples/presets` folder too. Create the desired preset and call `preset.apply_to(vehicle)` before the vehicle enters the scene tree. The preset duplicates its wheel and subsystem resources to avoid sharing mutable tuning data between vehicles.

## Option B: Add GVPT to an existing Godot project

1. Download and extract the repository ZIP, or clone the repository.
2. In the extracted files, locate `addons/gvpt`.
3. Copy the entire `gvpt` folder into your project's `res://addons/` folder. Create `addons` if it does not exist.
4. Your project should contain paths such as:
   - `res://addons/gvpt/plugin.cfg`
   - `res://addons/gvpt/plugin.gd`
   - `res://addons/gvpt/vehicle/gvpt_vehicle.gd`
   - `res://addons/gvpt/vehicle/gvpt_wheel_config.gd`
   - `res://addons/gvpt/vehicle/gvpt_engine_config.gd`
   - `res://addons/gvpt/vehicle/gvpt_transmission_config.gd`
   - `res://addons/gvpt/vehicle/gvpt_differential_config.gd`
   - `res://addons/gvpt/vehicle/gvpt_surface_profile.gd`
   - `res://addons/gvpt/vehicle/gvpt_tire_config.gd`
   - `res://addons/gvpt/vehicle/gvpt_stability_config.gd`
   - `res://addons/gvpt/vehicle/gvpt_axle_config.gd`
   - `res://addons/gvpt/vehicle/gvpt_aerodynamics_module.gd`
   - `res://addons/gvpt/vehicle/gvpt_damage_state.gd`
   - `res://addons/gvpt/vehicle/gvpt_telemetry_recorder.gd`
   - `res://addons/gvpt/vehicle/gvpt_debug_visualizer.gd`
   - `res://addons/gvpt/vehicle/gvpt_vehicle_module.gd`
   - `res://addons/gvpt/vehicle/gvpt_torque_vectoring_config.gd`
   - `res://addons/gvpt/vehicle/gvpt_motorcycle_lean_module.gd`
   - `res://addons/gvpt/vehicle/gvpt_motorcycle_lean_config.gd`
   - `res://addons/gvpt/vehicle/gvpt_vehicle_preset.gd`
   - `res://addons/gvpt/vehicle/gvpt_aerodynamics_config.gd`
   - `res://addons/gvpt/vehicle/gvpt_damage_visual_binding.gd`
   - `res://addons/gvpt/vehicle/gvpt_damage_visual_controller.gd`
5. Return to Godot and allow the filesystem scan/import to finish.
6. Open **Project > Project Settings > Plugins** and enable **Godot Vehicle Physics Toolkit**.
7. Attach `gvpt_vehicle.gd` to a `RigidBody3D` chassis, then assign wheel configuration resources and engine/transmission resources in the Inspector.

The current editor plugin is intentionally minimal; it is an addon entry point and does not yet add a custom dock or inspector. The vehicle script and its resource scripts provide the actual runtime functionality.

For detailed parameter explanations and suggested tuning order, see `docs/TUNING_GUIDE.md`.

## Configure the wheel resources

Create one `GVPTWheelConfig` resource for each wheel. Set:
- `mount_position`: wheel mount in the chassis local coordinates (+X right, +Y up, -Z forward).
- `radius`, suspension rest length/travel, spring rate, and damping.
- `can_steer`: enable for steering wheels.
- `drive_weight`: 0 for undriven wheels; positive values for driven wheels.
- `drive_group`: use `front` or `rear` to select the axle differential.
- `rotational_inertia` and `max_brake_torque_nm`.
- `axle_group` (`front`/`rear`) for anti-roll bars; toe and camber for wheel alignment.

On the vehicle, assign a front and/or rear `GVPTDifferentialConfig`. Open mode is the default. Limited-slip and locked-approximation modes use an experimental speed-based torque bias and are not yet physically calibrated. Optional driver assists, torque vectoring, aerodynamics, and motorcycle lean assistance are configured through their resources/modules.

## Important

This branch is experimental and has not yet been runtime-validated. Test it on a copy of your project first. Check the Godot Output and Debugger panels for script parse errors and runtime warnings. Do not treat the current tire or differential model as production-ready.
