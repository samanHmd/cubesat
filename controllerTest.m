out = sim('cubeSat','StopTime','75000');

ts = out.logsout.getElement('omega_norm').Values;

t = double(ts.Time(:));
w = double(squeeze(ts.Data));
w = w(:);

% De-tumbling requirements
target = 0.01;       % rad/s
holdTime = 300;      % seconds

% Plot angular speed and target
figure;
plot(t,w,'LineWidth',1.2);
hold on;
yline(target,'r--','Detumbling target');
xlabel('Time (s)');
ylabel('||omega|| (rad/s)');
title('B-dot Detumbling Performance');
grid on;

% Identify continuous intervals below target
below = w <= target;

changes = diff([false; below; false]);

starts = find(changes == 1);
ends = find(changes == -1) - 1;

durations = t(ends) - t(starts);

idx = find(durations >= holdTime,1,'first');

if isempty(idx)
    fprintf('Target not yet achieved.\n');
    fprintf('Final angular speed: %.6f rad/s\n',w(end));
else
    completionTime = t(starts(idx)) + holdTime;
    fprintf('Detumbling completed at %.1f seconds.\n',completionTime);
    fprintf('Approximately %.2f orbits.\n',completionTime/5677);
    xline(completionTime,'g--','Completion');
end