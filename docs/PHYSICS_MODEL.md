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

## First-pass tire forces

The tire approximation projects contact-point velocity onto a steered wheel-forward axis and a lateral axis. Lateral force opposes lateral velocity. Service braking and handbrake generate longitudinal force opposing motion. Engine drive force is added to the same longitudinal channel. Combined longitudinal and lateral force is capped by a simplified friction circle, so drive, braking, and cornering compete for the same estimated tire grip.

Longitudinal slip speed is the difference between wheel surface speed (angular velocity multiplied by radius) and contact-point longitudinal speed. The implementation normalizes this difference by the greater of the absolute wheel-surface speed, absolute contact speed, and a configurable low-speed reference. The ratio is bounded to [-3, 3] before a linear force response is calculated. The combined longitudinal/lateral force is then capped by the simplified friction circle. Tire reaction torque is fed back into wheel rotation. This is a normalized slip-ratio approximation, not a Pacejka model; tire relaxation, load sensitivity, and calibrated combined-slip behavior remain future work.

## Initial powertrain

The engine resource supplies idle RPM, redline RPM, peak torque, engine braking strength, RPM response rate, and an optional normalized torque curve. A null torque curve uses a broad built-in torque plateau.

The transmission resource supplies gear ratios, final drive, drivetrain efficiency, shift duration, and automatic shift thresholds. Default ratio indices are 0 = reverse, 1 = neutral, and 2 onward = forward gears.

Engine RPM is estimated from vehicle forward speed, average driven-wheel radius, selected gear ratio, and final drive. With the clutch disengaged or transmission in neutral, RPM moves toward a throttle-dependent free-rev target. When coupled, RPM moves toward estimated drivetrain speed. A gear change briefly interrupts torque for the configured shift duration.

Output torque is distributed according to each wheel's drive_weight. Each wheel has its own angular velocity and rotational inertia. Drive torque accelerates the wheel; tire longitudinal force creates an opposing reaction torque; brake input applies a configurable brake torque. When airborne, a driven wheel can spin up without applying tire force to the chassis. Longitudinal tire force is estimated from bounded normalized slip ratio and then combined with lateral force under the simplified friction-circle limit. Nonzero drive weights on front wheels configure FWD, rear wheels configure RWD, and both axles configure an AWD-style distribution. Each driven wheel also has a drive_group (`front` or `rear`). The vehicle can assign a separate differential resource to each axle. Open mode distributes axle torque according to wheel drive weights. Limited-slip-style mode biases more torque toward the slower-spinning wheel; locked-approximation mode applies a stronger version of the same bias. This is a simplified speed-based heuristic, not a clutch-pack differential with a torque-bias ratio or thermal model.

This is not a complete clutch or gearbox simulation. It does not model clutch torque capacity, gearbox inertia, torque-converter behavior, a physically constrained differential, torque vectoring, or a calibrated Pacejka tire curve.

## Surface grip profiles

A contacted collider can opt into a `GVPTSurfaceProfile` by defining metadata key `gvpt_surface_id` with a value matching a profile in the vehicle's `surface_profiles` array. Profiles independently scale longitudinal slip-force response and lateral force response; the lower multiplier also scales the combined friction-circle limit. Wheel-level grip multipliers remain active. A collider without a matching profile uses neutral multipliers of 1.0. This is a material-tag lookup, not a dynamic tire/material simulation.

## Runtime safeguards

Control values are clamped during physics integration because scripts can assign exported properties outside their Inspector ranges. On startup, the vehicle reports common configuration problems such as missing wheel resources, invalid wheel radii, an incomplete gear list, an unexpected reverse/neutral ratio convention, or an engine redline that is not above idle. These warnings do not replace proper configuration or runtime testing.

Disabling suspension leaves powertrain state and telemetry updating; it only skips wheel raycasts and wheel forces.

## Telemetry

wheel_telemetry stores per-wheel contact and force measurements. powertrain_telemetry reports engine RPM, engine and wheel torque, gear index and ratio, clutch engagement, shift state, and estimated vehicle speed. Signals are emitted after each physics update.

## Current limitations and validation

- One ray per wheel; no multi-ray contact patch.
- Engine RPM is still estimated from chassis speed rather than individual driven-wheel angular velocity.
- The longitudinal tire model uses bounded normalized slip ratio with a linear force response, not Pacejka.
- No true clutch capacity or physically constrained differential model.
- Differential locking is an initial speed-based torque-bias heuristic.
- No steering geometry, tire relaxation, or load sensitivity.
- The first-pass tire model is not Pacejka and is not production-grade.
- Runtime behavior, collision edge cases, and tuning still need validation in Godot 4.8.

Validation should cover settling on flat ground, wheel contact, spring/damper response, throttle acceleration, reverse, neutral free-rev, gear shifts, engine braking, braking while cornering, and FWD/RWD/AWD torque distribution.
