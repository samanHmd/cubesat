
# MAG-001 — Magnetic-Field Magnitude Preservation

## Objective

Verify that the transformation of Earth's magnetic-field vector from the inertial reference frame to the CubeSat body frame preserves its magnitude.

For the transformation:

\[
\mathbf{B}_b=A(q)\mathbf{B}_I
\]

a valid rotational transformation must satisfy:

\[
\|\mathbf{B}_b\|=\|\mathbf{B}_I\|
\]

## Test Configuration

- Model: `cubeSat.slx` (MATLAB R2026b)
- Solver: `ode15s`
- Solver relative tolerance: `1e-6` (model default)
- Simulation duration: 600 seconds
- Magnetic-field signals: `B_I` and `B_b`
- Environmental disturbances: Enabled
- B-dot controller: Enabled
- Model parameters: Default values from `init.m`

## Verification Method

Both magnetic-field vectors were retrieved directly from the Simulink signal logs.

At each simulation timestamp, their Euclidean magnitudes were calculated:

\[
B_I(t)=\|\mathbf{B}_I(t)\|
\]

\[
B_b(t)=\|\mathbf{B}_b(t)\|
\]

The relative magnitude discrepancy was defined as:

\[
e_B(t)=\frac{|B_b(t)-B_I(t)|}{B_I(t)}
\]

The maximum discrepancy over the simulation was used as the verification metric.

## Acceptance Criteria

The provisional numerical acceptance criterion was:

\[
\max_t e_B(t) < 10^{-12}
\]

This threshold verifies numerical magnitude preservation and is not a spacecraft-level magnetic-field accuracy requirement.

## Recorded Results

| Quantity | Result |
|---|---:|
| Simulation duration | 600 s |
| Maximum relative magnitude error | 5.352822e-16 |
| Acceptance threshold | 1.0e-12 |
| Test status | PASS |

The maximum discrepancy was approximately at double-precision floating-point accuracy.

## Evidence

![Magnetic-Field Magnitude Preservation](../results/MAG-001_magnitude_error.png)

- [Simulation data](../results/MAG-001_data.mat)
- [Editable MATLAB figure](../results/MAG-001_magnitude_error.fig)
- Reproducible test script: `tests/test_magnetic_field_magnitude.m`

## Conclusion

MAG-001 passed the magnitude-preservation test over the 600-second simulation.

The transformation between inertial and body reference frames preserved the magnetic-field magnitude to numerical precision for the tested trajectory.

## Limitations

- This test verifies magnitude preservation, not the absolute accuracy of Earth's magnetic-field model.
- It does not independently validate the direction of the transformed magnetic-field vector.
- It does not prove correct quaternion normalization or attitude accuracy.
- Longer-duration behavior and alternative initial conditions have not been assessed.
- The acceptance threshold is provisional.
