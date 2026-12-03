
# DET-001 — Nominal B-dot Detumbling

## Objective
Verify that the B-dot controller reduces CubeSat angular
velocity below 0.01 rad/s for at least 300 seconds.

## Test Configuration
- Model: cubeSat.slx (MATLAB R2026b)
- Initial angular velocity: [0.2, 0.3, 0.4] rad/s
- Controller gain: K_B = 4.43e-5
- Magnetorquer saturation: +/-0.05 A·m² per axis
- Magnetic dipole tilt: 11 degrees
- Solver: ode15s
- Relative tolerance: 1e-6

## Acceptance Criteria
||omega|| <= 0.01 rad/s continuously for 300 seconds.

## Results
- Initial angular speed: 0.5385 rad/s
- Completion time: 74,968.5 seconds
- Orbital revolutions: approximately 13.21
- Result: PASS

## Test Implementation
tests/test_detumbling_completion.m

## Evidence
![Nominal B-dot Detumbling](../results/DET-001_omega_norm.png)

- [Simulation data](../results/DET-001_data.mat)
- [Editable MATLAB figure](../results/DET-001_omega_norm.fig)
- Test script: `tests/test_detumbling_completion.m`

The simulation ran for 75,000 seconds.
The detumbling completion criterion was met at 74,968.5 seconds.

## Limitations
Result applies to the nominal simulation configuration.
Robustness and numerical convergence tests remain pending.
