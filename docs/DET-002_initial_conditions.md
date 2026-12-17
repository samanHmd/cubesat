# DET-002 — Detumbling Under Different Initial Conditions

## Objective

Evaluate the robustness of the CubeSat B-dot detumbling controller under different initial angular velocities.

The objective is to determine whether the controller can reduce spacecraft angular speed below the specified threshold for different initial rotation magnitudes and directions.

## Test Configuration

- Model: `cubeSat.slx` (MATLAB R2026b)
- Solver: `ode15s`
- Relative tolerance: `1e-6` (model default)
- Simulation duration: 75,000 seconds per case
- B-dot controller gain: `K_B = 4.43e-5`
- Magnetorquer saturation: ±0.05 A·m² per axis
- Gravity-gradient and magnetic disturbances: Enabled
- Initial quaternion: Default configuration from `init.m`

All model parameters were held constant except the initial angular velocity.

## Initial Conditions

| Case | Initial angular velocity (rad/s) | Initial angular speed (rad/s) |
|---|---|---:|
| Baseline (DET-001) | [0.2, 0.3, 0.4] | 0.538516 |
| DET-002-A | [0.1, -0.15, 0.25] | 0.308221 |
| DET-002-B | [-0.2, -0.3, -0.4] | 0.538516 |

DET-002-A evaluates a lower initial angular speed with a different direction.

DET-002-B evaluates the opposite angular velocity vector while maintaining the baseline initial angular speed.

## Verification Method

Each case was simulated using the actual CubeSat Simulink model.

The angular speed was calculated from the logged `omega_norm` signal.

The detumbling requirement was:

\[
\|\omega(t)\| \leq 0.01 \text{ rad/s}
\]

for at least 300 seconds.

Completion time was calculated as the start of the first qualifying below-threshold interval plus 300 seconds.

The verification uses consecutive logged simulation samples. It does not mathematically establish the absence of threshold crossings between samples.

## Acceptance Criteria

A test case passes when the logged angular speed remains at or below `0.01 rad/s` for a sampled interval lasting at least 300 seconds, within the 75,000-second simulation.

Both alternative initial-condition cases must pass for DET-002 to be considered successful under the tested conditions.

## Recorded Results

| Metric | DET-002-A | DET-002-B |
|---|---:|---:|
| Initial angular speed (rad/s) | 0.308221 | 0.538516 |
| Final angular speed (rad/s) | 0.006522 | 0.000898 |
| Minimum angular speed (rad/s) | 0.006294 | 0.000715 |
| Completion time (s) | 59,188.9 | 60,071.1 |
| Approximate orbital periods | 10.43 | 10.58 |
| Result | PASS | PASS |

### Baseline Comparison

The previously verified DET-001 baseline completed detumbling at approximately 74,968.5 seconds.

Both alternative cases reached the detumbling requirement earlier than the baseline.

DET-002-A was also simulated twice and reproduced the same reported completion time and final angular speed.

## Evidence

### DET-002-A

![DET-002-A Detumbling Performance](../results/DET-002_A_omega_norm.png)

- [Simulation data](../results/DET-002_A_data.mat)
- [Editable MATLAB figure](../results/DET-002_A_omega_norm.fig)

### DET-002-B

![DET-002-B Detumbling Performance](../results/DET-002_B_omega_norm.png)

- [Simulation data](../results/DET-002_B_data.mat)
- [Editable MATLAB figure](../results/DET-002_B_omega_norm.fig)

### Test Implementation

Automated verification script: `tests/test_detumbling_initial_conditions.m`

The two individual cases have been executed and their evidence archived. The combined automated script has been created but has not yet been executed as an end-to-end verification run.

## Conclusion

DET-002 passed for both tested alternative initial angular velocities.

The B-dot controller successfully reduced spacecraft angular speed below the specified threshold and maintained it for the required sampled interval in both simulations.

These results demonstrate successful detumbling under the selected initial conditions, including a reversed initial angular velocity vector.

## Limitations and Follow-up

- Only two alternative initial angular velocities were evaluated.
- The tests do not establish global controller stability or robustness across all initial conditions.
- No variations in orbital conditions, spacecraft inertia, actuator limits, or controller gain were included.
- Numerical solver convergence remains to be evaluated under NUM-001.
- Completion criteria were evaluated using logged numerical samples.
- The combined automated verification script still requires an end-to-end execution.
- Further robustness testing may include additional initial conditions and parameter uncertainty.

## Updated Verification — ode45

Following the adoption of ode45 as the default solver,
both alternative initial conditions were retested.

### Configuration

- Solver: ode45
- Relative tolerance: 1e-6
- Absolute tolerance: auto
- Simulation duration: 75,000 seconds
- Output sampling interval: 10 seconds
- B-dot gain: 4.43e-5
- Detumbling target: 0.01 rad/s for at least 300 seconds

### Regression Results

| Metric | DET-002-A | DET-002-B |
|---|---:|---:|
| Initial condition error | 0 | 0 |
| Minimum angular speed (rad/s) | 0.00621321 | 0.00087127 |
| Final angular speed (rad/s) | 0.00639031 | 0.00092206 |
| Longest sampled hold (s) | 15,820 | 15,230 |
| Completion time (s) | 59,480 | 60,070 |
| Result | PASS | PASS |

Both cases satisfied the detumbling acceptance
criterion within the original 75,000-second window.

The completion times are consistent with the
historical ode15s results, which were 59,188.9 s
and 60,071.1 s, respectively.

### Archived Evidence

- results/DET-002_A_ode45_regression.mat
- results/DET-002_B_ode45_regression.mat

Evidence commit: bd69736.

### Conclusion

DET-002 passes under the updated ode45 baseline
for both tested initial angular velocities.

These results support the controller's performance
under the selected conditions, but do not establish
global robustness or convergence under multiple
ode45 tolerance settings.

The 300-second hold criterion was evaluated using
sampled simulation outputs rather than a formal
continuous-time guarantee.