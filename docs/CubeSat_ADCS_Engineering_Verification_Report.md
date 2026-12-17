# CubeSat Attitude Determination and Control System
## Engineering Verification Report

**Project:** CubeSat Orbital Dynamics, Attitude Dynamics, and B-dot Detumbling Simulation

**Platform:** MATLAB/Simulink R2026b

**Report version:** 1.0 — Initial Verification Baseline

**Date:** December 2026

**Repository:** https://github.com/samanHmd/cubesat

**Verification baseline:** Commit `d6ffb5e`

---

## 1. Executive Summary

This report presents the engineering verification results for a CubeSat orbital and attitude dynamics simulation developed in MATLAB/Simulink.

The implemented model includes two-body orbital motion, rigid-body rotational dynamics, quaternion attitude propagation, environmental disturbance torques, a simplified Earth magnetic-field model, and B-dot detumbling control using magnetorquers.

A structured verification program was conducted to assess the physical consistency of the model, actuator behavior, detumbling performance, and numerical solution accuracy.

Eight verification activities have been documented, covering orbital conservation, quaternion normalization, magnetic-field transformations, magnetorquer operation, detumbling under multiple initial conditions, and numerical convergence.

**Principal findings:**

- Orbital energy and angular momentum conservation satisfied the specified numerical tolerances.
- Magnetic-field magnitude preservation and magnetorquer torque orthogonality were verified to approximately floating-point precision.
- Magnetorquer saturation behavior was characterized for two B-dot controller gains.
- The controller achieved the prescribed detumbling target under the baseline configuration and two alternative initial angular velocities.
- Quaternion normalization and attitude accuracy showed significant sensitivity to solver tolerances.
- One-orbit numerical convergence was demonstrated through progressively tighter solver configurations.
- Long-duration detumbling completion was found to be sensitive to solver accuracy near the angular-speed threshold.

**Overall assessment:** The model has demonstrated several important physical and control-system properties. However, complete numerical verification of the long-duration attitude-control response remains unresolved.

The project is therefore considered **partially verified**, with outstanding numerical-accuracy issues documented for further investigation.

## 2. System Description

### 2.1 Orbital Dynamics

The spacecraft translational motion is modeled using the two-body gravitational equation:

\[
\ddot{\mathbf r}=-\frac{\mu}{\|\mathbf r\|^3}\mathbf r
\]

where the Earth's gravitational parameter is:

\[
\mu=398600.4418\ \text{km}^3/\text{s}^2
\]

The baseline initial orbital radius is 6878.137 km, with an initial velocity selected for a circular two-body orbit.

### 2.2 Attitude Dynamics

The spacecraft is modeled as a rigid body with inertia matrix:

\[
I=\operatorname{diag}(0.02,\ 0.03,\ 0.04)\ \text{kg}\cdot\text{m}^2
\]

The simulation propagates angular velocity and attitude using rigid-body rotational dynamics and scalar-last quaternion kinematics.

### 2.3 Environmental Disturbances

The model includes:

- Gravity-gradient torque.
- Magnetic disturbance torque associated with a residual spacecraft magnetic dipole.
- A simplified, tilted, rotating Earth magnetic dipole field.

The environmental model is intended for simulation and control-development purposes, not high-fidelity geomagnetic prediction.

### 2.4 Attitude Control

The implemented B-dot controller calculates magnetic dipole commands from changes in the measured body-frame magnetic field.

Magnetorquer control torque is generated according to:

\[
\mathbf T_{\mathrm{MTQ}}=\mathbf m_{\mathrm{cmd,sat}}\times\mathbf B_b
\]

Magnetic dipole commands are limited to ±0.05 A·m² per axis.

The baseline B-dot gain is:

\[
K_B=4.43\times10^{-5}
\]

The controller's detumbling target is:

\[
\|\boldsymbol\omega\|\leq0.01\ \text{rad/s}
\]

maintained for at least 300 seconds.

## 3. Verification Methodology

Verification activities were organized into individually identified tests.

Each activity was structured around:

1. A defined objective and measured property.
2. A documented simulation configuration.
3. A numerical verification method.
4. Explicit acceptance criteria or characterization metrics.
5. Archived simulation data and figures.
6. A MATLAB test script and technical report.
7. Status tracking in the central verification register.

The tests use logged signals from the actual Simulink model rather than independently generated example trajectories.

Acceptance thresholds used for numerical consistency tests are provisional engineering criteria. They have not yet been derived from formal spacecraft mission requirements.

Verification results therefore establish behavior within the specified simulation configurations, not universal correctness of the complete spacecraft model.

## 4. Verification Results Summary

| ID | Verification activity | Recorded result | Status |
|---|---|---|---|
| ORB-001 | Orbital conservation | Energy error 1.608e-6; angular momentum error 8.040e-7 | PASS |
| ATT-001 | Quaternion norm | 2.903128e-5 with tightened solver; default configuration fails | Conditional PASS |
| MAG-001 | Magnetic-field magnitude preservation | Maximum relative error 5.352822e-16 | PASS |
| MTQ-001 | Magnetorquer saturation | Gain-dependent saturation quantified across three axes | Complete |
| MTQ-002 | Magnetorquer torque orthogonality | Maximum normalized error 1.772420e-16 | PASS |
| DET-001 | Nominal detumbling | Completion at 74,968.5 s under baseline solver | Conditional PASS |
| DET-002 | Alternative initial conditions | Both tested cases achieved detumbling | PASS |
| NUM-001 | Numerical solver convergence | One-orbit convergence observed; long-duration sensitivity unresolved | OPEN |

Detailed test configurations, numerical evidence, and individual limitations are available in the verification reports linked below.

## 5. Detailed Findings

### 5.1 Orbital Conservation — ORB-001

The two-body orbital dynamics were evaluated over approximately one orbital period.

The maximum relative deviations were:

| Quantity | Maximum relative deviation | Acceptance limit |
|---|---:|---:|
| Specific orbital energy | 1.608e-6 | 1e-4 |
| Specific angular momentum | 8.040e-7 | 1e-4 |

Both quantities satisfied the specified acceptance criterion.

This result supports the numerical consistency of the implemented two-body orbital dynamics over the tested duration.

**Evidence:** [ORB-001 Verification Report](ORB-001_orbital_conservation.md)

### 5.2 Quaternion Normalization — ATT-001

Quaternion normalization was evaluated over approximately one orbit using different numerical solver tolerances.

| Configuration | Maximum absolute norm-squared error |
|---|---:|
| Default solver, RelTol 1e-6 | 3.054722e-2 |
| Tightened solver, RelTol 1e-9 | 2.903128e-5 |

The provisional acceptance criterion was:

\[
\max_t|q^Tq-1|<10^{-4}
\]

The tightened configuration passed, while the default solver configuration failed.

The substantial decrease in error with tighter tolerances indicates that numerical integration contributes significantly to quaternion norm drift.

Independent verification of the quaternion kinematic equations and a final decision regarding numerical integration settings remain outstanding.

**Evidence:** [ATT-001 Verification Report](ATT-001_quaternion_norm.md)

### 5.3 Magnetic-Field Transformation — MAG-001

The transformation between inertial-frame and body-frame magnetic-field vectors was checked for magnitude preservation.

Over a 600-second simulation:

\[
\max e_B=5.352822\times10^{-16}
\]

This satisfied the provisional acceptance criterion of `1e-12`.

The result confirms magnitude preservation to numerical precision for the tested trajectory. It does not independently establish correct magnetic-field direction or geomagnetic model accuracy.

**Evidence:** [MAG-001 Verification Report](MAG-001_magnetic_field_magnitude.md)

### 5.4 Magnetorquer Saturation — MTQ-001

Actuator saturation was evaluated over 18,000 seconds for two controller gains.

| Axis | K = 2e-5 | K = 4.43e-5 |
|---|---:|---:|
| X | 48.626% | 78.241% |
| Y | 49.145% | 78.694% |
| Z | 14.031% | 25.773% |

Increasing controller gain increased the proportion of time that the requested dipole exceeded the actuator limits.

These results characterize control-command saturation but do not directly quantify electrical power consumption, actuator efficiency, or hardware thermal loading.

**Evidence:** [MTQ-001 Verification Report](MTQ-001_saturation_characterization.md)

### 5.5 Magnetorquer Torque Orthogonality — MTQ-002

Magnetorquer torque was verified to be perpendicular to the local body-frame magnetic-field vector.

The maximum normalized orthogonality error was:

\[
e_{\max}=1.772420\times10^{-16}
\]

The result satisfied the provisional acceptance criterion of `1e-12`.

This verifies the orthogonality property of the implemented torque calculation for the tested nonzero-torque samples.

It does not independently validate the commanded torque magnitude or actuator hardware dynamics.

**Evidence:** [MTQ-002 Verification Report](MTQ-002_magnetorquer_orthogonality.md)

### 5.6 Nominal Detumbling — DET-001

The baseline simulation used:

\[
\boldsymbol\omega_0=[0.2,\ 0.3,\ 0.4]^T\ \text{rad/s}
\]

with an initial angular speed of approximately 0.538516 rad/s.

The default solver configuration satisfied the prescribed detumbling criterion at 74,968.5 seconds, corresponding to approximately 13.21 orbital periods.

However, subsequent numerical analysis demonstrated that this result is sensitive to solver tolerance near the angular-speed threshold.

Therefore, the original completion time is retained as a baseline simulation result, but it is not considered a numerically robust prediction.

**Evidence:** [DET-001 Verification Report](DET-001_nominal_detumbling.md)

### 5.7 Alternative Initial Conditions — DET-002

Two additional initial angular velocities were evaluated using the baseline controller and solver configuration.

| Case | Initial angular velocity (rad/s) | Completion time |
|---|---|---:|
| DET-002-A | [0.1, -0.15, 0.25] | 59,188.9 s |
| DET-002-B | [-0.2, -0.3, -0.4] | 60,071.1 s |

Both cases achieved the specified detumbling requirement based on the logged simulation samples.

DET-002-A also reproduced the previously recorded result in a second simulation.

The results provide evidence of successful detumbling for the two selected alternative conditions. They do not establish general controller robustness or numerical convergence across those cases.

The combined automated test script has been created but has not yet been executed end-to-end.

**Evidence:** [DET-002 Verification Report](DET-002_initial_conditions.md)

### 5.8 Numerical Solver Convergence — NUM-001

Numerical convergence was investigated by tightening the tolerances of the `ode15s` solver while keeping the implemented physical model and controller parameters unchanged.

Five solver configurations were compared over approximately one orbit using common specified output timestamps.

The tightest available solution, with `RelTol = 1e-11` and `AbsTol = 1e-13`, was used as a numerical reference.

| RelTol | Angular velocity difference (rad/s) | Position difference (m) | Attitude difference (deg) |
|---|---:|---:|---:|
| 1e-6 | 0.073317 | 43.098 | 179.78 |
| 1e-8 | 8.3285e-4 | 0.44716 | 2.1325 |
| 1e-9 | 7.536e-5 | 0.044418 | 0.20515 |
| 1e-10 | 7.6373e-6 | 0.0041488 | 0.019586 |

The differences decreased systematically as solver tolerances tightened.

This supports numerical convergence over the tested orbital duration. The reference is a higher-accuracy numerical approximation rather than an exact solution.

#### Long-duration sensitivity

A separate 75,000-second study compared the default solver with a tightened configuration.

| Metric | Default | Tightened |
|---|---:|---:|
| RelTol | 1e-6 | 1e-8 |
| First below-target sample | 74,668.5 s | 74,512.9 s |
| Longest below-target interval | 331.53 s | 58.276 s |
| Final angular speed | 0.0099866 rad/s | 0.010114 rad/s |
| Completion criterion | PASS | Not achieved |

Both trajectories approached the prescribed threshold, but only the default configuration maintained a qualifying below-threshold interval.

This demonstrates that the binary detumbling completion result is sensitive to numerical settings.

**NUM-001 remains OPEN.** Convergence over one orbit does not establish long-duration convergence of the controlled spacecraft response.

**Evidence:** [NUM-001 Verification Report](NUM-001_numerical_convergence.md)

### 5.9 Updated Solver Verification — ode45

A subsequent investigation identified ode45 as a more
numerically reliable solver for the current model.
At RelTol = 1e-6 and AbsTol = auto, the maximum
quaternion norm-squared error over one orbit was
1.754819e-12.
One-orbit convergence against a tighter ode45 solution
(RelTol = 1e-9, AbsTol = 1e-11) showed:

- Maximum attitude disagreement: 0.000430 degrees.
- Maximum angular velocity difference: 4.032334e-7 rad/s.

Two 80,000-second detumbling simulations using ode45
(RelTol = 1e-6 and 1e-8) produced:

- Completion time: 75,360 seconds in both runs.
- Longest sampled below-target hold: 4,940 seconds.
- Maximum angular-speed disagreement: 6.122870e-8 rad/s.

The simulation datasets and reproducible MATLAB test
script have been archived in the repository.
Following these tests, the R2026b master model's default
solver was changed to ode45, RelTol = 1e-6,
AbsTol = auto (commit d91a669).
Historical results obtained with ode15s remain valid
as records of their original test configurations.
The updated solver demonstrates strong numerical
agreement, but continuous-time detumbling threshold
compliance and broader regression verification remain
outstanding.

### 5.10 Physics Regression Verification — ode45

Following the change to the default ode45 solver, five
verification activities were repeated or reevaluated
using the updated numerical configuration.

| Test | ode45 result | Status |
|---|---|---|
| ORB-001 | Energy error 1.218733e-13; angular momentum error 6.100295e-14 | PASS |
| ATT-001 | Maximum quaternion norm-squared error 1.991296e-12 (baseline); 2.462475e-13 (tight) over 80,000 s | PASS |
| MAG-001 | Maximum magnetic-field magnitude error 5.347686e-16 | PASS |
| MTQ-001 | Saturation characteristics reproduced for both controller gains | Complete |
| MTQ-002 | Maximum normalized orthogonality error 2.118803e-16 | PASS |

For MTQ-001, the ode45 saturation percentages were:

| B-dot gain | X | Y | Z |
|---|---:|---:|---:|
| 2e-5 | 48.833% | 49.387% | 14.112% |
| 4.43e-5 | 78.473% | 78.519% | 26.037% |

The largest difference from the original ode15s
saturation measurements was 0.264 percentage points.

All five regression activities produced acceptable
results under the updated solver configuration.

The original ode15s verification evidence remains
archived separately.

The new regression datasets were archived in
commit 92336d7.

Detumbling robustness and remaining numerical
verification activities require separate assessment.

## 6. Open Engineering Issues

The following items require further investigation before the simulation can be considered fully verified.

| Priority | Issue | Required follow-up |
|---|---|---|
| High | Default-solver quaternion norm drift | Independently verify quaternion kinematics and evaluate numerical accuracy and normalization strategies. |
| High | Solver-sensitive nominal detumbling completion | Establish long-duration numerical convergence and reassess completion time. |
| High | Significant default-solver attitude discrepancy | Determine appropriate solver settings and quantify the numerical error over relevant mission durations. |
| Medium | Limited initial-condition coverage | Extend detumbling testing across additional angular velocity directions and magnitudes. |
| Medium | Automated regression coverage | Execute the combined DET-002 script and validate reproducibility end-to-end. |
| Medium | Provisional acceptance criteria | Define engineering tolerances based on explicit simulation and mission-performance requirements. |
| Future | Actuator and sensing realism | Introduce relevant hardware dynamics, measurement errors, and parameter uncertainty as the project develops. |

## 7. Verification Limitations

This verification program establishes selected physical and numerical properties of the implemented simulation, but it is not a complete spacecraft qualification or validation campaign.

Important limitations include:

- The orbital and magnetic environments are simplified.
- The simulations have not been validated against independent flight or hardware measurements.
- Quaternion kinematic equations have not yet undergone a separate independent implementation check.
- Long-duration numerical convergence remains unresolved.
- Detumbling completion is evaluated using discrete logged samples.
- Controller robustness has been evaluated over a limited set of initial conditions.
- Sensor noise, actuator electrical dynamics, calibration errors, and detailed hardware limitations have not been fully evaluated.
- Some acceptance criteria are provisional rather than derived from formal mission requirements.

These limitations must remain visible when interpreting the reported results.

## 8. Recommended Next Engineering Activities

The next development phase should prioritize resolving numerical uncertainty before expanding the controller architecture.

**Priority 1 — Numerical accuracy**

Investigate the source of quaternion norm drift, independently check the attitude propagation equations, and determine appropriate numerical integration and normalization methods.

**Priority 2 — Long-duration detumbling convergence**

Repeat selected long-duration simulations under sufficiently refined numerical configurations to determine whether the detumbling completion metric stabilizes.

**Priority 3 — Regression verification**

Create a repeatable verification workflow that automatically evaluates the established test cases and identifies changes in their results after model modifications.

**Priority 4 — Extended robustness**

Expand the controller evaluation to additional initial angular velocities, spacecraft parameters, magnetic conditions, and actuator constraints.

**Priority 5 — Future control development**

After resolving the most significant numerical issues, proceed with additional attitude-control capabilities and, eventually, hardware-oriented or real-time implementations.

## 9. Overall Engineering Assessment

The implemented CubeSat simulation has demonstrated several verified physical and mathematical relationships, including two-body orbital conservation, magnetic-field magnitude preservation, and magnetorquer torque orthogonality.

The B-dot controller also demonstrated successful reduction of spacecraft angular speed under three tested initial conditions.

Nevertheless, numerical convergence analysis revealed that the default solver configuration can produce substantial attitude discrepancies and that the nominal detumbling completion decision changes under tighter numerical tolerances.

These findings do not invalidate the entire simulation. They identify specific limitations that must be resolved before numerical accuracy and long-duration controller performance can be considered established.

**Final assessment: Partially verified simulation baseline.**

The current project provides a documented engineering foundation for continued CubeSat attitude-control development, with archived numerical evidence, reproducible analyses, and explicitly identified verification gaps.

---

## Appendix A — Verification Documents

| Test ID | Detailed report |
|---|---|
| ORB-001 | [Orbital Conservation](ORB-001_orbital_conservation.md) |
| ATT-001 | [Quaternion Norm Verification](ATT-001_quaternion_norm.md) |
| MAG-001 | [Magnetic-Field Magnitude Preservation](MAG-001_magnetic_field_magnitude.md) |
| MTQ-001 | [Magnetorquer Saturation](MTQ-001_saturation_characterization.md) |
| MTQ-002 | [Torque Orthogonality](MTQ-002_magnetorquer_orthogonality.md) |
| DET-001 | [Nominal Detumbling](DET-001_nominal_detumbling.md) |
| DET-002 | [Alternative Initial Conditions](DET-002_initial_conditions.md) |
| NUM-001 | [Numerical Convergence](NUM-001_numerical_convergence.md) |

The central tracking document is [verification_register.md](verification_register.md).

## Appendix B — Repository Organization

- `model/` — Simulink model files and compatibility export.
- `init.m` — Simulation constants and initialization parameters.
- `setup_project.m` — MATLAB project setup.
- `tests/` — Verification scripts.
- `results/` — Archived simulation datasets and figures.
- `docs/` — Technical verification reports.
- `visualization/` — CubeSat simulation dashboard.

The recorded tests were conducted using the MATLAB/Simulink R2026b master model. The R2025b compatibility export has not been separately covered by this verification report.

---

**End of report**