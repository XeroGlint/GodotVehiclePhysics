# GVPT Tuning Guide

This guide describes a safe starting point for configuring a four-wheel vehicle. Values are starting estimates, not universal real-world constants. Validate each change in the demo before tuning a production vehicle.

## 1. Chassis setup

1. Create a `RigidBody3D` for the vehicle chassis.
2. Add a collision shape that roughly matches the chassis mass distribution.
3. Attach `addons/gvpt/vehicle/gvpt_vehicle.gd`.
4. Set a realistic chassis mass. The demo uses 1200 kg as a simple test value.
5. Keep the chassis local axes aligned with Godot's convention: +X right, +Y up, -Z forward.
6. Ensure the ground is on a layer included by `suspension_collision_mask`.

## 2. Wheel layout

Create one `GVPTWheelConfig` per wheel. `mount_position` is in chassis-local coordinates.

For a conventional four-wheel layout:
- Front wheels have negative local Z and usually `can_steer = true`.
- Rear wheels have positive local Z and usually `can_steer = false`.
- Use negative/positive X to place left/right wheels.
- Set each wheel radius to the physical rolling radius.

Wheel mount points should sit above the expected ground contact point by approximately the configured suspension rest length plus wheel radius. Check the raycast and suspension telemetry before tuning tire forces.

## 3. Suspension

The suspension uses a spring-damper approximation:

- Spring force: `spring_rate × compression`
- Damper force: `damping_coefficient × compression_velocity`
- Final suspension force is clamped so it cannot pull the chassis toward the ground.

Tune in this order:
1. Set wheel positions, radius, rest length, and travel.
2. Adjust spring rate to support the vehicle without excessive sag or bouncing.
3. Increase compression damping if the chassis oscillates after landing.
4. Adjust rebound damping if the wheel extends too quickly or feels unstable.
5. Inspect per-wheel compression and force telemetry.

A rough static starting estimate for equal load distribution is:
`spring_rate ≈ (vehicle_mass × gravity) / (wheel_count × expected_static_compression)`

This estimate ignores weight transfer, suspension geometry, and unsprung mass.

## 4. Tire forces and slip ratio

GVPT estimates longitudinal slip ratio as:

`slip_ratio = (wheel_surface_speed - contact_longitudinal_speed) / max(abs(wheel_surface_speed), abs(contact_longitudinal_speed), minimum_slip_speed_reference)`

The result is clamped to [-3, 3]. The low-speed reference avoids division instability near standstill. The selected tire model converts slip ratio and slip angle into forces, then longitudinal and lateral forces are limited together by a simplified friction circle.

- Increase `longitudinal_slip_stiffness` for a stronger longitudinal response.
- Increase `lateral_stiffness` for stronger resistance to sideways slip.
- Increase the wheel's `grip_multiplier` to raise its combined grip limit.
- Adjust `lateral_grip_multiplier` for the wheel's lateral response.
- Set `minimum_slip_speed_reference` cautiously; larger values soften low-speed slip response.

These legacy stiffness values are used by LINEAR mode. The Pacejka-style mode uses the B/C/D/E parameters in `GVPTTireConfig`; neither mode is calibrated to measured tire data.

## 5. Advanced tire model

Assign a `GVPTTireConfig` to the vehicle:
- `model = LINEAR` preserves the original simple response.
- `model = PACEJKA_APPROXIMATION` uses configurable B/C/D/E shape parameters for longitudinal slip ratio and lateral slip angle.
- `load_sensitivity` reduces grip at loads above `reference_load_newtons`.
- `relaxation_length` smooths force response; zero disables smoothing.
- `camber_thrust_coefficient` controls the simplified camber contribution.

Start with the default coefficients. Change one axis at a time and compare telemetry. These values are not calibrated for a specific tire.

Wheel toe and camber are configured per wheel. Toe changes the wheel's effective heading; camber rotates its lateral force axis and contributes a simplified camber-thrust term.

## 6. Anti-roll bars and driver assists

Set each wheel's `axle_group` to `front` or `rear`. Configure `front_axle.anti_roll_stiffness` and `rear_axle.anti_roll_stiffness` to couple left/right suspension compression. Start low; excessive stiffness can make one-wheel bumps harsh.

ABS, TCS, and ESC are configured through `GVPTStabilityConfig`. Torque vectoring is configured with `GVPTTorqueVectoringConfig` and biases torque toward the outside wheel while steering. The demo toggles ABS/TCS/ESC with F1/F2/F3 and torque vectoring with F7. These are game-oriented approximations, so tune thresholds conservatively and test braking and cornering separately.

## 7. Aerodynamics, damage, modules, and debug tools

Add `GVPTAerodynamicsModule` to `vehicle_modules` and assign a `GVPTAerodynamicsConfig`. Drag grows with speed squared; downforce also grows with speed squared. Set `apply_downforce_at_center_of_mass = false` and tune `downforce_position_offset_local` to shift the aerodynamic load and create pitch/roll moments. Check the force scale at your game's top speed.

Use `apply_component_damage(component, amount)` and `repair_component(component, amount)` to change component health. Enable `collision_damage_enabled` to apply body damage above `collision_damage_threshold_mps`; severe impacts can also damage the engine. Listen to `component_damaged` to drive UI or visual effects. Use `GVPTDamageVisualBinding` resources with `GVPTDamageVisualController` to scale/rotate visual nodes as component health falls and optionally detach nodes at a health threshold. This is transform-based visual deformation; mesh-vertex damage and debris physics are not automatic.

Custom force modules should extend `GVPTVehicleModule` and override `physics_step(vehicle, state)`. Keep expensive work out of per-wheel loops where possible. Add `GVPTDebugVisualizer` to the scene and call `attach(vehicle)` to draw suspension rays, contact normals, and tire-force vectors. The demo toggles this overlay with F6. The optional `GVPTMotorcycleLeanModule` can be attached to a two-wheel vehicle setup to provide a basic lean spring-damper assist; it is not a full motorcycle simulation.

## 8. Engine temperature and forced induction

The engine resource includes ambient temperature, heat generation, cooling rate, overheat derating, turbo spool, and supercharger torque bonus. These are deliberately simple approximations. Enable turbo/supercharger only when needed, and check engine temperature telemetry under sustained throttle.

Transmission resources expose clutch torque capacity and an optional automatic torque-converter multiplier. The converter is a speed-difference approximation, not a fluid simulation.

## 9. Engine and transmission

The engine resource provides idle RPM, redline, peak torque, engine braking, RPM response, and an optional torque curve. The curve X axis is normalized RPM (0 to 1), and Y is a torque multiplier (0 to 1).

The transmission uses this gear-index convention:
- 0: reverse (negative ratio)
- 1: neutral (zero ratio)
- 2 onward: forward gears

Tune gear ratios and final drive together. Higher numerical ratios multiply wheel torque more strongly but reduce wheel speed at a given engine RPM. Drivetrain efficiency scales delivered torque.

Automatic shifting is a simple RPM-threshold system. Clutch torque capacity and torque-converter multiplication are included as approximations; gearbox inertia, clutch heat, and converter fluid dynamics are not simulated.

## 10. Drive layout and differentials

Each wheel's `drive_weight` determines its share of the total drive torque. Use:
- Rear-wheel drive: positive drive weights only on rear wheels.
- Front-wheel drive: positive drive weights only on front wheels.
- All-wheel drive: positive drive weights on both axles.

Set `drive_group` to `front` or `rear` so the correct axle differential resource is used. Open mode is the neutral baseline. Limited-slip-style and locked-approximation modes bias torque toward slower-spinning wheels using a heuristic. `maximum_torque_bias_ratio` caps the bias factor and `preload_torque_nm` adds bias when wheel speeds differ. These are not physically constrained clutch-pack differentials; unequal drive weights also affect the final axle torque ratio.

## 11. Surface profiles

Add `GVPTSurfaceProfile` resources to the vehicle's `surface_profiles` array. Set the contacted collider's metadata key `gvpt_surface_id` to the matching `surface_id`.

The demo defines example profiles:
- asphalt: 1.0 longitudinal / 1.0 lateral
- gravel: 0.65 longitudinal / 0.7 lateral
- ice: 0.12 longitudinal / 0.1 lateral

These values are illustrative tuning presets, not measured material properties.

## 12. Validation checklist

Before using GVPT in another project, check all of the following in Godot 4.8:

- [ ] Project imports without script parse errors.
- [ ] Vehicle settles on flat ground without launching or sinking.
- [ ] All wheel raycasts detect the intended ground.
- [ ] Suspension compression and rebound are stable.
- [ ] Vehicle accelerates forward and can select reverse.
- [ ] Neutral allows engine free-rev without drive torque.
- [ ] Gear shifts interrupt torque for the configured duration.
- [ ] Service brake and handbrake slow the vehicle.
- [ ] Steering produces the expected direction.
- [ ] FWD, RWD, and AWD configurations distribute torque to intended wheels.
- [ ] Surface tags produce distinguishable grip behavior.
- [ ] Linear and Pacejka-approximation tire modes produce stable, expected force trends.
- [ ] Slip angle, load sensitivity, and relaxation respond without force spikes.
- [ ] Anti-roll bars behave symmetrically over one-wheel bumps.
- [ ] ABS/TCS/ESC can be toggled and do not destabilize the vehicle.
- [ ] Aerodynamic drag and downforce scale with speed.
- [ ] Engine temperature, overheat derating, turbo spool, and clutch limits behave as configured.
- [ ] Component damage reduces the intended system performance and repairs restore it.
- [ ] CSV telemetry writes a usable file under user://.
- [ ] No errors or repeated warnings appear in the Output and Debugger panels.

Do not describe a build as validated until this checklist has actually been run.
