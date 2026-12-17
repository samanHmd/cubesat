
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

## Numerical robustness note

A follow-up solver-sensitivity check was performed near the 0.01 rad/s detumbling threshold.
The default configuration (ode15s, RelTol = 1e-6) satisfied the completion criterion, with the angular speed remaining below the target for more than 300 s.
A tightened solver configuration produced a very similar trajectory, but the response hovered around the threshold and did not remain below it long enough to satisfy the same completion rule.

Conclusion: the nominal B-dot controller demonstrates detumbling behavior, but the exact completion time at the 0.01 rad/s threshold is numerically sensitive.

## Updated Verification — ode45

Following the numerical solver investigation, the
nominal detumbling test was repeated with ode45.

### Configuration

- Solver: ode45
- Relative tolerances: 1e-6 and 1e-8
- Absolute tolerances: auto and 1e-10
- Simulation duration: 80,000 seconds
- Output sampling interval: 10 seconds
- Initial angular velocity: [0.2, 0.3, 0.4] rad/s
- B-dot gain: 4.43e-5

### Results

| Metric | Baseline | Tightened |
|---|---:|---:|
| Completion time (s) | 75,360 | 75,360 |
| Longest sampled hold (s) | 4,940 | 4,940 |
| Final angular speed (rad/s) | 0.00850022 | 0.00850028 |
| Maximum quaternion norm error | 1.991296e-12 | 2.462475e-13 |

The maximum angular-speed disagreement between the
two simulations was 6.122870e-8 rad/s.

Both simulations satisfied the 300-second sampled
hold criterion within 80,000 seconds.

However, the original 75,000-second acceptance window
was insufficient with ode45.

### Conclusion

The nominal B-dot controller demonstrated numerically
consistent detumbling performance using ode45.

The verified sampled completion time for the extended
80,000-second test is 75,360 seconds.

The historical ode15s results are retained separately.
The 300-second hold was evaluated using 10-second
samples, not a formal continuous-time guarantee.

### Evidence

- results/NUM-001_ode45_baseline.mat
- results/NUM-001_ode45_tight.mat
- tests/test_ode45_long_duration.m