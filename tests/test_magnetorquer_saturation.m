
%% MTQ-001 - Magnetorquer Saturation Comparison

setup_project;

% Test configuration
gains = [2e-5, 4.43e-5];
m_max = 0.05;
stopTime = 18000;

satPct = zeros(numel(gains), 3);

for k = 1:numel(gains)

    K_B = gains(k);

    fprintf('\nTesting K_B = %.3e\n', K_B);

    out = sim('cubeSat', 'StopTime', num2str(stopTime));

    % Read raw magnetic dipole command from Simulink
    ts = out.logsout.getElement('m_raw').Values;

    t = double(ts.Time(:));
    m = double(squeeze(ts.Data));

    if size(m,1) ~= numel(t)
        m = m.';
    end

    assert(size(m,2) == 3, ...
        'Expected three magnetorquer components.');

    % Calculate time spent beyond actuator limits
    saturated = abs(m) > m_max;

    satPct(k,:) = 100 * ...
        trapz(t, double(saturated), 1) / ...
        (t(end) - t(1));

end

% Display results
T = table(gains(:), satPct(:,1), ...
    satPct(:,2), satPct(:,3), ...
    'VariableNames', {'K_B','X_pct','Y_pct','Z_pct'});

disp(T);

% Save numerical results
writetable(T, fullfile('results', ...
    'MTQ-001_saturation_results.csv'));

save(fullfile('results', ...
    'MTQ-001_saturation_data.mat'), ...
    'gains', 'satPct', 'm_max', 'stopTime');

% Create comparison figure
fig = figure('Color','w');

bar(satPct.');

set(gca, 'XTickLabel', {'X','Y','Z'});
ylabel('Time in saturation (%)');
xlabel('Magnetorquer axis');
title('MTQ-001 - Saturation Comparison');

legend('K = 2e-5', 'K = 4.43e-5', ...
    'Location','best');

ylim([0 100]);
grid on;

% Save figure
exportgraphics(fig, fullfile('results', ...
    'MTQ-001_saturation.png'), 'Resolution',300);

savefig(fig, fullfile('results', ...
    'MTQ-001_saturation.fig'));

% Restore default controller gain
K_B = 4.43e-5;

disp('MTQ-001 completed. Results saved.');
