
# ATT-001 — Quaternion Norm Verification

## Objective

Verify that the quaternion propagated by the CubeSat attitude kinematics model maintains unit norm throughout the simulation.

For the scalar-last quaternion:

\[
q = [q_1,\ q_2,\ q_3,\ q_4]^T
\]

the normalization condition is:

\[
q^Tq = 1
\]

## Test Configuration

- Model: `cubeSat.slx` (MATLAB R2026b)
- Solver: `ode15s`
- Simulation duration: approximately one orbit (5,677 seconds)
- Initial quaternion: `[0; 0; sin(22.5°); cos(22.5°)]`
- Quaternion data source: Simulink signal `q`

Two solver configurations were evaluated:

| Parameter | Default | Tightened |
|---|---|---|
| Relative tolerance | 1e-6 | 1e-9 |
| Absolute tolerance | Model default | 1e-11 |

The tightened configuration was applied using `Simulink.SimulationInput`, without permanently modifying the model.

## Verification Method

The quaternion components were extracted from the actual Simulink simulation output.

The normalization error was calculated as:

\[
e_q(t) = q^T(t)q(t)-1
\]

The verification metric was:

\[
e_{\max} = \max_t |e_q(t)|
\]

## Acceptance Criteria

The provisional numerical acceptance criterion is:

\[
e_{\max} < 10^{-4}
\]

This threshold is used for the current verification test and is not yet derived from a spacecraft-level attitude accuracy requirement.

## Recorded Results

### One-orbit comparison

| Solver configuration | Maximum error | Result |
|---|---:|---|
| Default tolerance | 3.054722e-2 | FAIL |
| Tightened tolerance | 2.903128e-5 | PASS |

The tightened configuration reduced maximum quaternion norm error by approximately 1,052 times.

### Numerical sensitivity — 600-second simulations

| Relative tolerance | Maximum error |
|---|---:|
| 1e-6 | 2.660674e-3 |
| 1e-8 | 2.765502e-5 |
| 1e-9 | 2.782860e-6 |

The error decreased systematically as the solver tolerances were tightened.

## Evidence

![Quaternion Norm Verification](../results/ATT-001_norm_error.png)

- [Simulation data](../results/ATT-001_data.mat)
- [Editable MATLAB figure](../results/ATT-001_norm_error.fig)
- Reproducible test script: `tests/test_quaternion_norm.m`

## Conclusion

ATT-001 passed under the tightened solver configuration, with a maximum quaternion norm error of `2.903128e-5`.

The default solver configuration did not satisfy the provisional acceptance criterion.

The tolerance sensitivity results strongly indicate that numerical integration contributes substantially to the observed quaternion norm drift.

## Limitations and Follow-up

- The default model solver configuration remains unchanged.
- Quaternion kinematics equations have not been independently verified by this test.
- The acceptance threshold is provisional.
- Numerical convergence and the influence of tighter solver settings on detumbling performance require further evaluation.
- A future engineering decision is required regarding permanent solver settings and/or quaternion renormalization.
