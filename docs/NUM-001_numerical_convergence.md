# NUM-001 — Numerical Solver Convergence Verification

## Objective

Evaluate the numerical sensitivity and convergence of the CubeSat orbital, attitude, and detumbling simulations.

The objective is to determine how numerical solver tolerances affect simulated spacecraft dynamics and the reliability of previously reported controller performance.

## Test Configuration

- Model: `cubeSat.slx` (MATLAB R2026b)
- Solver: `ode15s` (variable-step)
- Baseline relative tolerance: `1e-6`
- Baseline absolute tolerance: `auto`
- Controller gain: `K_B = 4.43e-5`
- Initial angular velocity: `[0.2; 0.3; 0.4]` rad/s
- Physical model and controller parameters: Unchanged

Two numerical sensitivity studies were performed:

1. One-orbit numerical convergence comparison.
2. Long-duration detumbling solver sensitivity comparison.

All tolerance variations were applied without permanently changing the saved model configuration.

## Part 1 — One-Orbit Numerical Convergence

### Method

Five solver configurations were evaluated over approximately one orbit (5,677 seconds).

| Configuration | Relative tolerance | Absolute tolerance |
|---|---|---|
| Baseline | 1e-6 | auto |
| Intermediate | 1e-8 | 1e-10 |
| Tight | 1e-9 | 1e-11 |
| Very tight | 1e-10 | 1e-12 |
| Numerical reference | 1e-11 | 1e-13 |

Simulink was configured to produce outputs at common specified timestamps, approximately 10 seconds apart.

The following quantities were compared:

- Angular velocity vector
- Orbital position vector
- Quaternion attitude orientation
- Angular speed magnitude

Maximum differences were calculated across the simulation interval.

The `1e-11` configuration was treated as the highest-accuracy available numerical reference, not as an exact analytical solution.

Quaternion comparisons were normalized and made sign-invariant to evaluate orientation rather than quaternion magnitude.

### Recorded Results

Maximum differences relative to the numerical reference:

| RelTol | Angular velocity (rad/s) | Position (m) | Attitude (deg) |
|---|---:|---:|---:|
| 1e-6 | 0.073317 | 43.098 | 179.78 |
| 1e-8 | 8.3285e-4 | 0.44716 | 2.1325 |
| 1e-9 | 7.536e-5 | 0.044418 | 0.20515 |
| 1e-10 | 7.6373e-6 | 0.0041488 | 0.019586 |

All three differences decreased substantially as the solver tolerances were tightened.

The results demonstrate a consistent numerical convergence trend over one orbit.

However, the baseline configuration exhibited particularly large attitude differences compared with the reference.

### Angular Speed Comparison

Angular speed was evaluated separately because it is the primary performance metric for the detumbling controller.

| RelTol | Maximum angular speed difference (rad/s) |
|---|---:|
| 1e-6 | 3.272632e-3 |
| 1e-8 | 3.385275e-5 |
| 1e-9 | 3.104035e-6 |
| 1e-10 | 3.163958e-7 |

Angular speed showed substantially less numerical sensitivity than attitude orientation over the one-orbit simulation.

This distinction is important when interpreting the detumbling results.

### One-Orbit Evidence

![Numerical Convergence](../results/NUM-001_convergence.png)

![Angular Speed Convergence](../results/NUM-001_angular_speed.png)

- [Raw convergence data](../results/NUM-001_convergence_raw.mat)
- [Numerical results](../results/NUM-001_convergence_results.csv)
- [Calculated errors](../results/NUM-001_errors.mat)
- [Angular speed data](../results/NUM-001_angular_speed_data.mat)
- [Editable convergence figure](../results/NUM-001_convergence.fig)
- [Editable angular speed figure](../results/NUM-001_angular_speed.fig)

## Part 2 — Long-Duration Detumbling Solver Sensitivity

### Objective

Determine whether tightening solver tolerances changes the reported detumbling completion result.

### Configuration

Two 75,000-second simulations were compared:

| Parameter | Baseline | Tightened |
|---|---|---|
| Solver | ode15s | ode15s |
| Relative tolerance | 1e-6 | 1e-8 |
| Absolute tolerance | auto | 1e-10 |
| Duration | 75,000 s | 75,000 s |

The detumbling requirement was:

Angular speed at or below `0.01 rad/s` for a continuous sampled interval of at least 300 seconds.

### Recorded Results

| Metric | Baseline | Tightened |
|---|---:|---:|
| First below-target sample (s) | 74,668.5 | 74,512.9 |
| Longest below-target interval (s) | 331.53 | 58.276 |
| Final angular speed (rad/s) | 0.0099866 | 0.010114 |
| Completion criterion | PASS | Not achieved |

The tightened solver reached the target earlier but did not remain below it for the required duration.

The baseline simulation satisfied the requirement with only approximately 31.5 seconds of margin beyond the required 300-second hold.

### Long-Duration Evidence

![Long-Duration Solver Sensitivity](../results/NUM-001_long_duration.png)

- [Tightened simulation data](../results/NUM-001_long_tight_data.mat)
- [Numerical comparison](../results/NUM-001_long_duration_results.csv)
- [Editable comparison figure](../results/NUM-001_long_duration.fig)
- Baseline data: `results/DET-001_data.mat`

## Engineering Interpretation

The one-orbit study provides strong evidence of numerical convergence as the solver tolerances are tightened.

However, the long-duration comparison demonstrates that the precise detumbling completion result is sensitive to numerical settings when angular speed approaches the specified threshold.

The original DET-001 result remains valid for its recorded baseline configuration, but its completion time has not been independently confirmed using a numerically converged long-duration solution.

Therefore, satisfactory convergence over one orbit cannot automatically be extended to 75,000-second detumbling simulations.

## Limitations

- The numerical reference is an approximation, not an exact solution.
- Relative and absolute tolerances were changed together.
- Common output timestamps improve comparison consistency but do not eliminate all numerical interpolation effects.
- No independent analytical reference is available for the complete controlled attitude dynamics.
- The longest detumbling simulation has been compared at only two solver configurations.
- The effect of tighter tolerances on DET-002 alternative initial conditions has not been assessed.
- No solver execution-time or computational-cost comparison was performed.
- No spacecraft-level numerical accuracy requirements have yet been established.

## Conclusion

**NUM-001 demonstrates clear numerical convergence over one orbit, but long-duration detumbling performance is not yet numerically verified.**

The current default solver configuration produces substantially different attitude trajectories from tighter solutions and yields a threshold-sensitive detumbling completion result.

The evidence supports further evaluation of solver accuracy before selecting permanent solver settings or treating the reported detumbling completion times as numerically robust.

NUM-001 should therefore remain open for final acceptance pending resolution of these limitations.


## Additional Investigation — ode45 Solver

### Quaternion Integration

At RelTol = 1e-6 and AbsTol = auto, the maximum
quaternion norm-squared errors over 600 seconds were:

| Solver | Maximum error |
|---|---:|
| ode15s | 2.660674e-3 |
| ode23t | 2.863734e-4 |
| ode45 | 2.307043e-13 |

For ode45 over 5,677 seconds, the maximum error
was 1.754819e-12.

### One-Orbit Numerical Convergence

Comparing ode45 at RelTol = 1e-6 against
RelTol = 1e-9, AbsTol = 1e-11:

- Maximum attitude disagreement: 0.000430 deg
- Maximum angular velocity difference: 4.032334e-7 rad/s

### Extended Detumbling Verification

Initial angular velocity: [0.2; 0.3; 0.4] rad/s
B-dot gain: 4.43e-5
Simulation duration: 80,000 seconds
Output sampling interval: 10 seconds

| Metric | Baseline | Tightened |
|---|---:|---:|
| Solver | ode45 | ode45 |
| RelTol | 1e-6 | 1e-8 |
| AbsTol | auto | 1e-10 |
| Minimum angular speed (rad/s) | 0.00832588 | 0.00832590 |
| Final angular speed (rad/s) | 0.00850022 | 0.00850028 |
| Longest sampled hold (s) | 4940 | 4940 |
| Completion time (s) | 75360 | 75360 |

Maximum angular-speed disagreement between the two
extended simulations: 6.122870e-8 rad/s.

### Interpretation

The ode45 simulations demonstrate substantially improved
quaternion norm preservation and close numerical agreement
under the tested solver tolerances.

The B-dot controller satisfies the 300-second sampled
detumbling hold criterion within 80,000 seconds.

The original 75,000-second acceptance window remains
insufficient for the converged ode45 result.

### Evidence Limitations

These results were recorded from MATLAB console output.
The extended simulation datasets were not preserved
between MATLAB Online sessions.

The reported completion time is based on 10-second
output sampling, not continuous-time threshold verification.

The saved model's default solver remains unchanged.

NUM-001 remains OPEN pending reproducible data archival,
final solver selection, and regression verification.