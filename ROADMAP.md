# Development Roadmap

GVPT is developed in small, testable milestones. A feature is not considered complete until it has a reproducible demo and documented tuning parameters.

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
- [ ] Add in-scene force/contact debug visualization

## 2. Tire and chassis behavior
- [x] Initial longitudinal braking and lateral tire forces
- [x] Basic service braking and rear/non-steering-wheel handbrake
- [x] Simplified friction-circle force limit
- [ ] Surface grip profiles
- [ ] Runtime validation and tire-force tuning

## 3. Powertrain
- [ ] Engine torque curve and RPM
- [ ] Clutch and gear ratios
- [ ] Manual and automatic shifting
- [ ] FWD, RWD, and AWD drive layouts

## 4. Advanced systems
- [ ] Differential models
- [ ] Drifting and stability assists
- [ ] Damage hooks
- [ ] Debug overlays and telemetry export

## 5. Release quality
- [ ] Automated validation project
- [ ] Documentation and tuning guide
- [ ] Example vehicle scenes
- [ ] Versioned release and compatibility notes
