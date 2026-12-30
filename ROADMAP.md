# Development Roadmap

GVPT is developed in small, testable milestones. A feature is not complete until it has a reproducible demo and documented tuning parameters.

## 0. Repository foundation
- [x] Godot 4.8 project configuration
- [x] MIT license and project documentation
- [x] Addon registration and demo scene

## 1. Suspension foundation
- [x] Wheel configuration resource
- [x] Raycast contact detection
- [x] Spring and damper force model
- [x] Four-wheel test vehicle scene
- [x] Per-wheel suspension telemetry
- [ ] Validate runtime stability in Godot 4.8
- [x] Add runtime force/contact debug visualization

## 2. Tire and chassis behavior
- [x] Initial longitudinal braking and lateral tire forces
- [x] Basic service braking and rear/non-steering-wheel handbrake
- [x] Simplified friction-circle force limit
- [x] Surface grip profiles using collider metadata tags
- [x] Surface profile demo course and grip tuning
- [ ] Runtime validation and tire-force tuning

## 3. Powertrain
- [x] Configurable engine torque curve and RPM state
- [x] Engine braking and drivetrain efficiency
- [x] Clutch pedal input and shift interruption
- [x] Manual and basic automatic shifting
- [x] Per-wheel configurable drive torque distribution (FWD/RWD/AWD setup)
- [x] Runtime control clamping and common configuration warnings
- [x] Initial wheel angular velocity and rotational inertia
- [x] Normalized slip-ratio longitudinal tire force and wheel reaction torque
- [x] Per-wheel brake torque and airborne wheel spin
- [ ] Validate wheel rotational dynamics and tune tire stiffness
- [x] Initial open/limited-slip-style/locked-approximation differential torque distribution
- [x] Configurable clutch torque-capacity approximation
- [ ] Full crankshaft/gearbox inertia and physically constrained differential models
- [ ] Runtime validation and powertrain tuning

## 4. Advanced systems
- [x] Initial axle differential torque-bias approximation
- [x] Configurable linear and simplified Pacejka-style tire curves
- [x] Slip angle, load sensitivity, tire relaxation, and camber thrust approximation
- [x] Toe/camber wheel alignment parameters
- [x] Front/rear anti-roll bar approximation
- [x] ABS, TCS, yaw-rate ESC, and steering-aware torque-vectoring approximations
- [x] Modular vehicle force resource architecture
- [x] Aerodynamic drag and downforce module
- [x] Component health, damage, and repair hooks
- [x] Engine thermal model and overheat torque derating
- [x] Turbo spool and supercharger torque bonus approximations
- [x] Clutch torque capacity and automatic torque-converter approximation
- [x] Live demo telemetry overlay
- [x] CSV telemetry recorder
- [x] Runtime suspension/contact/force debug visualization
- [x] Optional collision-speed-based component damage events
- [x] Transform-based damage deformation and configurable visual node detachment
- [ ] Mesh-vertex deformation and physical debris simulation
- [ ] Physically constrained differentials and full gearbox inertia
- [x] Preliminary motorcycle lean-assist module
- [ ] Complete motorcycle dynamics, tracked vehicles, trailers, and articulated vehicle modules
- [ ] Custom vehicle setup dock and editor-side resource creation tools

## 5. Release quality
- [x] Headless checks for slip ratio, grip cap, surface lookup, differential torque distribution, and preset configuration
- [x] Add headless demo scene and telemetry smoke test
- [x] Godot 4.8 GitHub Actions validation workflow
- [x] Documentation and tuning guide
- [x] Standalone addon README and bundled MIT license
- [x] Asset Library submission checklist
- [x] Starter compact FWD, sports RWD, and rally AWD vehicle presets
- [ ] Additional example vehicle scenes and vehicle-type presets
- [ ] Versioned release and compatibility notes

## Validation gate

Do not add wheel rotational dynamics or describe the current model as validated until the demo has been opened and run in Godot 4.8. At minimum, check settling on flat ground, wheel contact, suspension response, forward/reverse acceleration, neutral free-rev, shifting, engine braking, braking while cornering, and the configured driven-wheel distribution.
