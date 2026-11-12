%% Libration plot: delta vs time (run after the simulation)
% Assumes: q_log (and optionally w_log) are logged as Timeseries,
% and init.m has been run (mu, r0, I are in the workspace).

if exist('out','var')            % newer Simulink returns a SimulationOutput
    qts = out.q_log;
    if isprop(out,'w_log') || isfield(out,'w_log'), wts = out.w_log; end
else
    qts = q_log;
    if exist('w_log','var'), wts = w_log; end
end

t = qts.Time(:);
q = squeeze(qts.Data);
if size(q,1) == 4, q = q.'; end        % force N-by-4: [q1 q2 q3 q4]

n = sqrt(mu / r0(1)^3);                 % orbital rate [rad/s]

% Rotation angle about z (valid because the motion stays about z)
theta = 2*atan2(q(:,3), q(:,4));

% Libration angle relative to the orbital frame, wrapped to [-pi, pi]
x     = theta - n*t;
delta = atan2(sin(x), cos(x));          % [rad]

% Theory: small-angle libration frequency and period
w_lib = n*sqrt(3*(I(2,2) - I(1,1)) / I(3,3));
T_th  = 2*pi / w_lib;
d0    = delta(1);                       % initial tilt (should be ~5 deg)

%% Measured period from zero crossings
idx = find(delta(1:end-1).*delta(2:end) < 0);
tc  = t(idx) - delta(idx).*(t(idx+1) - t(idx)) ./ (delta(idx+1) - delta(idx));
if numel(tc) >= 2
    T_meas = 2*mean(diff(tc));          % crossings are half a period apart
else
    T_meas = NaN;                       % run longer than 13000 s
end

%% Plots
figure('Name','Libration test');
subplot(2,1,1);
plot(t, rad2deg(delta), 'LineWidth', 1.5); hold on;
plot(t, rad2deg(d0)*cos(w_lib*t), '--', 'LineWidth', 1.2);
grid on; xlabel('Time [s]'); ylabel('\delta [deg]');
legend('Simulation', 'Small-angle theory', 'Location', 'best');
title(sprintf('Libration: T_{meas} = %.0f s, T_{theory} = %.0f s', T_meas, T_th));

subplot(2,1,2);
if exist('wts','var')
    wz = squeeze(wts.Data);
    if size(wz,1) == 3, wz = wz.'; end
    plot(wts.Time, wz(:,3), 'LineWidth', 1.5); hold on;
    yline(n, '--');
    legend('\omega_z', 'n');
    ylabel('\omega_z [rad/s]');
else
    plot(t, abs(q(:,1).^2 + q(:,2).^2 + q(:,3).^2 + q(:,4).^2), 'LineWidth', 1.5);
    ylabel('|q|^2');
end
grid on; xlabel('Time [s]');

fprintf('n = %.4e rad/s\n', n);
fprintf('Initial delta = %.3f deg\n', rad2deg(d0));
fprintf('Theory period  = %.0f s\n', T_th);
fprintf('Measured period = %.0f s (%.2f %% off)\n', T_meas, 100*(T_meas-T_th)/T_th);