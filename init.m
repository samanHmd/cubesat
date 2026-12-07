% =========================================================================
% Simulink Initialization Script: CubeSat Orbit + Attitude Simulation
% =========================================================================

%% 1. Orbital Initial Conditions & Constants
% Initial position vector (km)
r0 = [6878.137; 0; 0];
tau = 0.01;
m_max = 0.05;


% Earth's gravitational parameter (km^3/s^2)
mu = 398600.4418;

% Initial velocity vector (km/s)
v0 = [0; sqrt(mu/r0(1)); 0];

%% 2. Attitude Initial Conditions

% Default initial angular velocity (rad/s)
w0 = [0.2; 0.3; 0.4];

% Optional override for verification experiments
if exist('w0_override','var') && ~isempty(w0_override)
    w0 = w0_override(:);
end

% Initial quaternion [q1 q2 q3 q4]^T
% Scalar-last convention
% Identity attitude:
q0 = [0;
    0;
    sin(deg2rad(22.5));
    cos(deg2rad(22.5))];

q_v_0 = q0(1:3);

q4_0 = q0(4);

%% 3. Spacecraft Inertia Properties

% Principal moments of inertia (kg*m^2)
I = diag([0.02, 0.03, 0.04]);

% Inverse inertia matrix
I_inv = diag(1 ./ diag(I));


%% 4. External Torque

% External body torque (N*m)
% Zero for torque-free rigid-body validation
tau0 = [0;
    0;
    0];

m_hat = [0;0;1];
k_mag = 7.9e6; %t*km^3

% Default B-dot gain (allow test scripts to override it)
if ~exist('K_B','var') || isempty(K_B)
    K_B = 4.43e-5;
end

%% 5. Simulation Configuration

% Relative solver tolerance
rel_tol = 1e-6;

% Simulink model name
model_name = 'cubeSat';

%Residual spacecraft magnetic dipole moment (A*m^2)
m_sat = [0.01;0.005;-0.008];

GG_on = 1;
MAG_on = 1;

%% 6. Apply Solver Settings to Simulink Model





