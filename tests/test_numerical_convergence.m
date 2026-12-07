
%% NUM-001 - Numerical Convergence Verification
% Recalculate verification results from archived Simulink data.

setup_project;

%% Part 1 - One-Orbit Numerical Convergence

data = load('results/NUM-001_convergence_raw.mat');

W = data.W;
R = data.R;
Q = data.Q;
Xref = data.Xref;
relTols = data.relTols;

% Highest-accuracy numerical reference
Wref = Xref{1};
Rref = Xref{2};
Qref = Xref{3};

Qref = Qref ./ vecnorm(Qref,2,2);

n = numel(W);

omegaError = zeros(n,1);
positionError = zeros(n,1);
attitudeError = zeros(n,1);
speedError = zeros(n,1);

for k = 1:n

    % Angular velocity vector difference (rad/s)
    omegaError(k) = max( ...
        vecnorm(W{k}-Wref,2,2));

    % Orbital position difference (m)
    positionError(k) = 1000 * max( ...
        vecnorm(R{k}-Rref,2,2));

    % Quaternion orientation difference (degrees)
    Qa = Q{k} ./ vecnorm(Q{k},2,2);

    c = abs(sum(Qa.*Qref,2));
    c = min(1,max(0,c));

    attitudeError(k) = max( ...
        2*acos(c)*180/pi);

    % Angular speed difference (rad/s)
    speedError(k) = max(abs( ...
        vecnorm(W{k},2,2) - vecnorm(Wref,2,2)));

end

oneOrbit = table( ...
    string(relTols(:)), ...
    omegaError,positionError, ...
    attitudeError,speedError, ...
    'VariableNames', { ...
    'RelTol','OmegaError_rad_s', ...
    'PositionError_m','AttitudeError_deg', ...
    'SpeedError_rad_s'});

fprintf('\nNUM-001 - One-Orbit Convergence\n');
disp(oneOrbit);

%% Part 2 - Long-Duration Solver Sensitivity

baseline = load('results/DET-001_data.mat');
tight = load('results/NUM-001_long_tight_data.mat');

times = {baseline.t(:),tight.tTight(:)};
speeds = {baseline.w(:),tight.wTight(:)};

configuration = ["Default";"Tightened"];
relTol = [1e-6;1e-8];

target = 0.01;
holdTime = 300;

firstCrossing = nan(2,1);
longestHold = zeros(2,1);
completionTime = nan(2,1);
finalSpeed = zeros(2,1);
passed = false(2,1);

for k = 1:2

    t = times{k};
    w = speeds{k};

    assert(numel(t)==numel(w) && ...
        all(diff(t)>0), ...
        'Invalid logged time-series data.');

    below = w <= target;
    changes = diff([false;below;false]);

    starts = find(changes==1);
    ends = find(changes==-1)-1;

    if ~isempty(starts)

        firstCrossing(k) = t(starts(1));

        durations = t(ends)-t(starts);
        longestHold(k) = max(durations);

        idx = find(durations>=holdTime,1,'first');

        if ~isempty(idx)
            passed(k) = true;
            completionTime(k) = ...
                t(starts(idx)) + holdTime;
        end
    end

    finalSpeed(k) = w(end);
end

longDuration = table( ...
    configuration,relTol,firstCrossing, ...
    longestHold,completionTime,finalSpeed,passed);

fprintf('\nNUM-001 - Long-Duration Sensitivity\n');
disp(longDuration);

%% Verification Conclusion

fprintf('\nNUM-001 Conclusion\n');
fprintf('One-orbit numerical convergence: Observed\n');
fprintf('Long-duration completion robustness: Not confirmed\n');
fprintf('Overall verification status: OPEN\n');
