# Physics Model

This document describes GVPT's implemented approximations and planned extensions. The code still requires runtime validation and tuning in Godot 4.8.

## Coordinate convention

The vehicle uses Godot's standard 3D convention: local +X is right, local +Y is up, and local -Z is forward. Wheel mount positions are expressed in the vehicle body's local coordinate system.

## Raycast suspension

Each wheel casts a ray from its mount point along the vehicle's local down axis. Ray length is rest length plus suspension travel plus wheel radius. The hit distance, less wheel radius, estimates suspension length; that length is clamped to configured travel.

## Spring and damper forces

The spring follows Hooke's law: spring force = spring rate multiplied by compression. The damper opposes suspension movement: damper force = damping coefficient multiplied by compression velocity. Compression damping is used while compressing; rebound damping is used while extending. The final suspension force cannot be negative.

## Applying force

Spring and damper forces are applied along the suspension-up axis at the raycast contact point. The direct-body-state API expects the force position and velocity-query offset as a world-space offset from the body origin; the implementation uses that convention. Applying force away from the centre of mass naturally produces pitch and roll. Godot's normal gravity integration remains enabled.

## Tire forces and slip dynamics

The tire approximation projects contact-point velocity onto a steered wheel-forward axis and a lateral axis. Lateral force opposes lateral velocity. Service braking and handbrake generate longitudinal force opposing motion. Engine drive force is added to the same longitudinal channel. Combined longitudinal and lateral force is capped by a simplified friction circle, so drive, braking, and cornering compete for the same estimated tire grip.

Longitudinal slip speed is the difference between wheel surface speed and contact-point longitudinal speed. It is normalized by the greater of wheel-surface speed, contact speed, and a configurable low-speed reference, then bounded to [-3, 3]. A selectable tire resource evaluates either the original linear response or a simplified steady-state Pacejka-style Magic Formula curve. Lateral response uses slip angle (atan of lateral speed over a low-speed-protected longitudinal speed). Load sensitivity reduces effective grip as vertical load rises above a reference load. Tire relaxation smooths the world-space tire force toward its target using a configurable relaxation length. Camber contributes a tunable thrust approximation. The combined longitudinal/lateral force is capped by a simplified friction circle. This is not a fully calibrated Pacejka 2002 implementation and does not include transient carcass dynamics or measured tire data.

## Initial powertrain

The engine resource supplies idle RPM, redline RPM, peak torque, engine braking strength, RPM response rate, and an optional normalized torque curve. A null torque curve uses a broad built-in torque plateau.

The transmission resource supplies gear ratios, final drive, drivetrain efficiency, shift duration, and automatic shift thresholds. Default ratio indices are 0 = reverse, 1 = neutral, and 2 onward = forward gears.

Engine RPM is estimated from average driven-wheel angular speed, selected gear ratio, and final drive. This allows wheelspin to influence the RPM estimate, but does not solve crankshaft inertia or clutch dynamics. With the clutch disengaged or transmission in neutral, RPM moves toward a throttle-dependent free-rev target. When coupled, RPM moves toward estimated drivetrain speed. A gear change briefly interrupts torque for the configured shift duration.

Output torque is distributed according to each wheel's drive_weight. Each wheel has its own angular velocity and rotational inertia. Drive torque accelerates the wheel; tire longitudinal force creates an opposing reaction torque; brake input applies a configurable brake torque. When airborne, a driven wheel can spin up without applying tire force to the chassis. Longitudinal tire force is estimated from bounded normalized slip ratio and then combined with lateral force under the simplified friction-circle limit. Nonzero drive weights on front wheels configure FWD, rear wheels configure RWD, and both axles configure an AWD-style distribution. Each driven wheel also has a drive_group (`front` or `rear`). The vehicle can assign a separate differential resource to each axle. Open mode distributes axle torque according to wheel drive weights. Limited-slip-style mode biases more torque toward the slower-spinning wheel; locked-approximation mode applies a stronger version of the same bias. The configurable torque-bias ratio caps the per-wheel bias factor, while preload adds a low-speed bias term. These remain speed-based distribution heuristics, not a physically constrained clutch-pack differential with side-gear forces, clutch temperature, or torque transfer through the axle.

Clutch torque is limited by a configurable capacity. An optional automatic torque-converter approximation multiplies torque based on engine-to-turbine speed difference. Engine temperature rises under throttle and cools with ambient temperature and vehicle speed; excessive temperature derates torque. Optional turbo spool and supercharger multipliers increase engine torque. These are lightweight game-oriented models: there is no crankshaft inertia, clutch heat model, gearbox inertia, hydraulic converter model, or turbo compressor/turbine map.

## Anti-roll bars and wheel alignment

Wheel configs can be assigned to an axle group and given toe/camber angles. Axle resources apply a force couple based on left/right suspension compression difference. This is a simple anti-roll bar approximation; it does not model real linkage geometry or motion ratios.

## Driver assistance systems

The optional stability resource provides:
- ABS: reduces brake torque when estimated braking slip exceeds its target, with a low-speed guard.
- TCS: reduces drive torque when signed drive slip exceeds its target, including reverse.
- ESC: applies a yaw-rate-based steering correction after a configurable activation threshold.
- Torque vectoring: biases axle torque toward the outside wheel during steering input, within a configurable maximum bias ratio.

These are game-oriented approximations. They do not reproduce OEM wheel-speed sensing, hydraulic control loops, yaw-moment allocation, or certified stability algorithms.

These systems are intentionally simplified game controls. They are not wheel-speed sensor models, hydraulic brake controllers, or vehicle-dynamics safety systems.

## Aerodynamics and modular force resources

Vehicle modules derive from `GVPTVehicleModule` and receive the vehicle and direct physics state each physics tick. The included aerodynamics module applies quadratic drag and speed-squared downforce using configurable air density, drag/downforce coefficients, reference areas, and a local center-of-pressure offset. Custom modules can implement additional forces without modifying the core vehicle script. The included motorcycle lean module is a preliminary roll spring-damper assist for a two-wheel setup; it is not a complete motorcycle tire, countersteering, or balance simulation.

## Component damage

The damage-state resource tracks engine, transmission, suspension, steering, brakes, tires, and body health. Engine torque, suspension force, steering input, brake torque, and tire grip are scaled by the corresponding health values. Games can call `apply_component_damage` and `repair_component`. Optional collision monitoring can apply body damage above a configured relative-impact-speed threshold and emit `component_damaged`. `GVPTDamageVisualController` can apply transform-based visual deformation and detach configured nodes; it does not deform mesh vertices or automatically create debris physics.

## Surface grip profiles

A contacted collider can opt into a `GVPTSurfaceProfile` by defining metadata key `gvpt_surface_id` with a value matching a profile in the vehicle's `surface_profiles` array. Profiles independently scale longitudinal slip-force response and lateral force response; the lower multiplier also scales the combined friction-circle limit. Wheel-level grip multipliers remain active. A collider without a matching profile uses neutral multipliers of 1.0. This is a material-tag lookup, not a dynamic tire/material simulation.

## Runtime safeguards

Control values are clamped during physics integration because scripts can assign exported properties outside their Inspector ranges. On startup, the vehicle reports common configuration problems such as missing wheel resources, invalid wheel radii, an incomplete gear list, an unexpected reverse/neutral ratio convention, or an engine redline that is not above idle. These warnings do not replace proper configuration or runtime testing.

Disabling suspension leaves powertrain state and telemetry updating; it only skips wheel raycasts and wheel forces.

## Telemetry

wheel_telemetry stores per-wheel contact and force measurements. powertrain_telemetry reports engine RPM, engine and wheel torque, gear index and ratio, clutch engagement, shift state, and estimated vehicle speed. Signals are emitted after each physics update.

## Current limitations and validation

- One ray per wheel; no multi-ray contact patch.
- Engine RPM is estimated from average driven-wheel angular speed; crankshaft inertia and a fully coupled drivetrain solver remain future work.
- The tire curve is a simplified steady-state Pacejka-style approximation, not a calibrated tire dataset.
- ABS/TCS/ESC use heuristic slip and yaw estimates rather than a full sensor/controller stack.
- The clutch and torque converter are simplified; no crankshaft, gearbox, or converter fluid dynamics.
- Differential locking is a speed-based torque-bias heuristic.
- Anti-roll bars omit linkage geometry and motion ratios.
- Optional collision monitoring applies speed-threshold damage to body and severe-impact engine health; visual mesh deformation and detachable components remain game-side.
- Aerodynamics omit ground-effect CFD, wind gust simulation, and aero balance maps.
- Motorcycle, tracked, trailer, and articulated multi-body vehicle dynamics are not included in the wheeled-car core.
- Runtime behavior, collision edge cases, and tuning still need validation in Godot 4.8.

Validation should cover settling on flat ground, wheel contact, spring/damper response, throttle acceleration, reverse, neutral free-rev, gear shifts, engine braking, braking while cornering, and FWD/RWD/AWD torque distribution.
