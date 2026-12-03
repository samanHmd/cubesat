out = sim('cubeSat','StopTime','18000');

ts = out.logsout.getElement('m_raw').Values;

t = ts.Time;
m = squeeze(ts.Data);

if size(m,1) ~= numel(t)
    m = m.';
end

sat = abs(m) > 0.05;

satPct = 100 * trapz(t,double(sat)) ...
    / (t(end)-t(1));

disp('Saturation percentage for X, Y, Z axes:');
disp(satPct);