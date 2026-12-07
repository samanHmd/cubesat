
%% ORB-001 - Orbital Conservation Verification

setup_project;
run('init.m');

% Simulate approximately one complete orbit
stopTime = 2*pi*sqrt(norm(r0)^3/mu);

out = sim('cubeSat', ...
    'StopTime', num2str(stopTime));

% Retrieve actual Simulink outputs
rts = out.logsout.getElement('r').Values;
vts = out.logsout.getElement('r_dot = v').Values;

t = double(rts.Time(:));
tv = double(vts.Time(:));

R = squeeze(double(rts.Data));
V = squeeze(double(vts.Data));

if size(R,1) ~= numel(t)
    R = R.';
end

if size(V,1) ~= numel(tv)
    V = V.';
end

assert(size(R,2)==3 && size(V,2)==3, ...
    'Expected 3-component position and velocity.');

% Align velocity samples with position timestamps
valid = t >= tv(1) & t <= tv(end);
t = t(valid);
R = R(valid,:);
V = interp1(tv,V,t,'linear');

% Specific orbital energy (km^2/s^2)
energy = 0.5*sum(V.^2,2) ...
    - mu./vecnorm(R,2,2);

% Specific angular momentum (km^2/s)
H = cross(R,V,2);

% Relative deviations from initial values
energyError = abs( ...
    (energy-energy(1))/energy(1));

hError = vecnorm(H-H(1,:),2,2) ...
    / norm(H(1,:));

% Maximum numerical deviations
maxEnergyError = max(energyError);
maxHError = max(hError);

% Provisional acceptance tolerance
tolerance = 1e-4;

passed = maxEnergyError < tolerance ...
    && maxHError < tolerance;

fprintf('\nORB-001 Results\n');
fprintf('Energy relative error: %.3e\n',maxEnergyError);
fprintf('Momentum relative error: %.3e\n',maxHError);
fprintf('Status: %s\n',string(passed));

% Plot verification results
fig = figure('Color','w');

tiledlayout(2,1);

nexttile;
plot(t,energyError,'LineWidth',1.2);
ylabel('Relative energy error');
title('ORB-001 - Orbital Conservation');
grid on;

nexttile;
plot(t,hError,'LineWidth',1.2);
xlabel('Time (s)');
ylabel('Relative momentum error');
grid on;

% Save evidence
save(fullfile('results','ORB-001_data.mat'), ...
    't','R','V','energy','H', ...
    'energyError','hError','tolerance');

exportgraphics(fig, ...
    fullfile('results','ORB-001_conservation.png'), ...
    'Resolution',300);

savefig(fig, ...
    fullfile('results','ORB-001_conservation.fig'));
