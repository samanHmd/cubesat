function cubesat_dashboard
% CUBESAT_DASHBOARD - Interactive MATLAB Online CubeSat animation.
%
% Requirements:
%   - cubeSat.slx and init.m accessible from MATLAB Online/MATLAB Drive.
%   - Required signal logging names (exact, case-sensitive):
%       'r', 'r_dot = v', 'omega', 'q',
%       'r_b', 'B_I', 'B_b', 'T_gg', 'T_mag', 'T_dist'.
%   - All physical quantities are read from Simulink logs. MATLAB does
%     not recompute magnetic field, disturbance torques or orbital dynamics.
%   - Rendering uses logged q to orient the body and logged vectors for
%     arrows. Interpolation and norms are display-only operations.
%   - Optional physical switches (strongly recommended): two Gain blocks
%     on T_gg and T_mag, using parameters GG_on and MAG_on respectively.
%     Both Gain outputs must be summed into the attitude torque input.
%   - Runs simulations first, then animates cached output. The playback
%     speed and camera controls do not change the numerical solver.
%
% The simulated rotation convention is scalar-LAST quaternion with
% A(q) = inertial-to-body DCM; rendered body orientation uses A(q)'.
%
% Start from MATLAB Command Window:
%   cubesat_dashboard
%
% The raw logged quaternion is not silently renormalized for display.
% As with all MATLAB Online scripts, verify against your model's log names.

modelName = 'cubeSat';
mu0 = 398600.4418;              % simulation input only (km^3/s^2)
Re = 6378.137;                % display-only altitude reference (km)

% Load the model only if necessary, then initialize base parameters.
if ~bdIsLoaded(modelName)
    load_system(modelName);
end
if exist('init.m','file') == 2
    evalin('base','run(''init.m'');');
end
P.r0    = baseVar('r0',[6878.137 0 0]);
P.v0    = baseVar('v0',[0 7.6126 0]);
P.w0    = baseVar('w0',[0.2;0.3;0.4]);
P.q0    = baseVar('q0',[0;0;0;1]);
P.mu    = baseVar('mu',mu0);
P.I     = baseVar('I',diag([0.02 0.03 0.04]));
P.I_inv = baseVar('I_inv',inv(P.I));
P.m_hat = baseVar('m_hat',[0;0;1]);
P.m_sat = baseVar('m_sat',[0.01;0.005;-0.008]);
P.k     = baseVar('k',baseVar('k_mag',7.9e6));
P.k_mag = baseVar('k_mag',P.k);
% Do NOT silently normalize inputs or change the magnetic coefficient.
% Preserve init.m parameters exactly; Simulink is the physics authority.
P.w0 = P.w0(:);
P.q0 = P.q0(:);
P.m_hat = P.m_hat(:);
P.m_sat = P.m_sat(:);

hasGG = hasGainVariable(modelName,'GG_on');
hasMag = hasGainVariable(modelName,'MAG_on');

% App state, held in this function's workspace for nested callbacks.
D = [];
cache = struct('key',{},'data',{});
simTime = 0;
playing = false;
playTimer = [];
lastTick = [];
seekDragging = false;
activeCam = 'Orbit overview';
render = struct();

% -----------------------------------------------------------------------
% Layout: two large 3D views, two plots, playback bar, control panel.
% -----------------------------------------------------------------------
fig = uifigure('Name','CubeSat | Interactive Simulation Dashboard', ...
    'Position',[40 45 1600 920],'Color',[0.96 0.97 0.99]);
fig.CloseRequestFcn = @onClose;
root = uigridlayout(fig,[1 2]);
root.ColumnWidth = {'1x',310};
root.RowHeight = {'1x'};
root.ColumnSpacing = 10;
root.Padding = [8 8 8 8];

main = uigridlayout(root,[3 2]);
main.Layout.Row = 1;
main.Layout.Column = 1;
main.RowHeight = {'2.4x','1.1x',85};
main.ColumnWidth = {'1x','1x'};
main.RowSpacing = 7;
main.ColumnSpacing = 7;
main.Padding = [0 0 0 0];

axOrbit = uiaxes(main);
axOrbit.Layout.Row = 1;
axOrbit.Layout.Column = 1;
axBody = uiaxes(main);
axBody.Layout.Row = 1;
axBody.Layout.Column = 2;
axRates = uiaxes(main);
axRates.Layout.Row = 2;
axRates.Layout.Column = 1;
axTorques = uiaxes(main);
axTorques.Layout.Row = 2;
axTorques.Layout.Column = 2;

% Rotation and zoom through the mouse, but not free panning (which can
% otherwise push Earth outside the viewport). View buttons can restore it.
try
    axOrbit.Interactions = [rotateInteraction zoomInteraction];
    axBody.Interactions = [rotateInteraction zoomInteraction];
catch
    % Older MATLAB Online releases may use default 3D interactions.
end

player = uigridlayout(main,[2 8]);
player.Layout.Row = 3;
player.Layout.Column = [1 2];
player.RowHeight = {30,28};
player.ColumnWidth = {80,80,82,82,85,92,'1x',118};
player.RowSpacing = 5;
player.ColumnSpacing = 5;
player.Padding = [5 3 5 3];

btnPlay = uibutton(player,'push','Text','Play', ...
    'ButtonPushedFcn',@onPlay);
btnPlay.Layout.Row = 1; btnPlay.Layout.Column = 1;
btnPause = uibutton(player,'push','Text','Pause', ...
    'ButtonPushedFcn',@onPause);
btnPause.Layout.Row = 1; btnPause.Layout.Column = 2;
btnStart = uibutton(player,'push','Text','|< Start', ...
    'ButtonPushedFcn',@onStart);
btnStart.Layout.Row = 1; btnStart.Layout.Column = 3;
btnBack = uibutton(player,'push','Text','-60 s', ...
    'ButtonPushedFcn',@(~,~)seekBy(-60));
btnBack.Layout.Row = 1; btnBack.Layout.Column = 4;
btnNext = uibutton(player,'push','Text','+60 s', ...
    'ButtonPushedFcn',@(~,~)seekBy(60));
btnNext.Layout.Row = 1; btnNext.Layout.Column = 5;
btnEnd = uibutton(player,'push','Text','End >|', ...
    'ButtonPushedFcn',@onEnd);
btnEnd.Layout.Row = 1; btnEnd.Layout.Column = 6;
info = uilabel(player,'Text','No data loaded', ...
    'HorizontalAlignment','right','FontWeight','bold');
info.Layout.Row = 1; info.Layout.Column = [7 8];
seek = uislider(player,'Limits',[0 6000],'Value',0);
seek.Layout.Row = 2; seek.Layout.Column = [1 7];
seek.ValueChangedFcn = @onSeek;
seek.ValueChangingFcn = @onSeekChanging;
seek.MajorTicks = [];
seek.MinorTicks = [];
clockLabel = uilabel(player,'Text','0 / 6000 s','HorizontalAlignment','right');
clockLabel.Layout.Row = 2; clockLabel.Layout.Column = 8;

panel = uipanel(root,'Title','Simulation & Display Controls', ...
    'FontWeight','bold');
panel.Layout.Row = 1;
panel.Layout.Column = 2;
side = uigridlayout(panel,[22 1]);
side.RowHeight = {24,28,24,28,24,28,24,28,24,28,24,28,24,28,28,28,28,28,30,28,24,'1x'};
side.Padding = [8 7 8 7];
side.RowSpacing = 3;
side.ColumnWidth = {'1x'};

makeLabel(1,'SIMULATION DURATION (seconds)');
durationInput = uieditfield(side,'numeric','Value',6000, ...
    'Limits',[10 86400],'RoundFractionalValues','on');
place(durationInput,2);
makeLabel(3,'INITIAL ANGULAR VELOCITY  [rad/s]');
wInput = uieditfield(side,'text','Value',vecText(P.w0));
place(wInput,4);
makeLabel(5,'INITIAL QUATERNION  [q1 q2 q3 q4]');
qInput = uieditfield(side,'text','Value',vecText(P.q0));
place(qInput,6);
makeLabel(7,'PHYSICAL DISTURBANCES (rerun required)');
checkGG = uicheckbox(side,'Text','Gravity-gradient torque', ...
    'Value',true,'ValueChangedFcn',@physicsChanged);
place(checkGG,8);
checkMag = uicheckbox(side,'Text','Residual magnetic torque', ...
    'Value',true,'ValueChangedFcn',@physicsChanged);
place(checkMag,9);
makeLabel(10,'PLAYBACK SPEED');
speedDrop = uidropdown(side,'Items',{'1x','10x','100x','1000x','MAX (5000x)'}, ...
    'Value','100x');
place(speedDrop,11);
makeLabel(12,'CAMERA MODE');
camDrop = uidropdown(side,'Items',{'Orbit overview','Follow CubeSat'}, ...
    'Value','Orbit overview','ValueChangedFcn',@changeCamera);
place(camDrop,13);
makeLabel(14,'VIEW & ANALYSIS');
showVectors = uicheckbox(side,'Text','Show environmental vectors', ...
    'Value',true,'ValueChangedFcn',@visibilityChanged);
place(showVectors,15);
showAxes = uicheckbox(side,'Text','Show body axes', ...
    'Value',true,'ValueChangedFcn',@visibilityChanged);
place(showAxes,16);
showTrail = uicheckbox(side,'Text','Show travelled orbit', ...
    'Value',true,'ValueChangedFcn',@visibilityChanged);
place(showTrail,17);
plotWindow = uidropdown(side, ...
    'Items',{'Around +/- 120 s','Around +/- 600 s','Full run'}, ...
    'Value','Around +/- 120 s','ValueChangedFcn',@(~,~)refreshPlots());
place(plotWindow,18);
btnRun = uibutton(side,'push','Text','Run / Load Simulation', ...
    'FontWeight','bold','BackgroundColor',[0.18 0.43 0.75], ...
    'FontColor',[1 1 1],'ButtonPushedFcn',@runSimulation);
place(btnRun,19);
camButtons = uigridlayout(side,[1 3]);
camButtons.ColumnWidth = {'1x','1x','1x'};
camButtons.Padding = [0 0 0 0];
camButtons.ColumnSpacing = 4;
place(camButtons,20);
uibutton(camButtons,'Text','Reset view', ...
    'ButtonPushedFcn',@resetCamera);
uibutton(camButtons,'Text','Zoom +', ...
    'ButtonPushedFcn',@(~,~)zoomCamera(0.72));
uibutton(camButtons,'Text','Zoom -', ...
    'ButtonPushedFcn',@(~,~)zoomCamera(1.38));
makeLabel(21,'STATUS / MODEL CONFIGURATION');
status = uitextarea(side,'Editable','off', ...
    'Value',{'Opening dashboard...'}, ...
    'FontSize',11);
place(status,22);

if ~hasGG || ~hasMag
    updateStatus({'Model ready; physics switches not fully installed.', ...
        'Add GG_on / MAG_on Gain blocks to enable OFF runs.', ...
        'Both ON uses existing model behavior.'});
else
    updateStatus({'Ready. Both disturbance switches detected.', ...
        'Physics changes require Run / Load Simulation.'});
end

% Plays after the initial simulation finishes.
drawnow;
runSimulation();

% ========================= NESTED CALLBACKS ==============================
    function makeLabel(rowNumber,txt)
        label = uilabel(side,'Text',txt,'FontWeight','bold', ...
            'FontSize',10,'FontColor',[0.24 0.29 0.39]);
        place(label,rowNumber);
    end

    function place(component,rowNumber)
        component.Layout.Row = rowNumber;
        component.Layout.Column = 1;
    end

    function updateStatus(lines)
        if isvalid(fig)
            status.Value = lines;
            drawnow limitrate;
        end
    end

    function physicsChanged(~,~)
        updateStatus({'Changed physics setting.', ...
            'Press Run / Load Simulation to apply it.', ...
            'Replay alone never changes the physics.'});
    end

    function runSimulation(varargin)
        if ~isvalid(fig), return; end
        onPause();
        try
            % Make the app's physics switch behavior explicit.
            if ~checkGG.Value && ~hasGG
                error(['No GG_on Gain block found in the model. ', ...
                       'Place a Gain = GG_on on the gravity-gradient torque ', ...
                       'branch, before summing torques.']);
            end
            if ~checkMag.Value && ~hasMag
                error(['No MAG_on Gain block found in the model. ', ...
                       'Place a Gain = MAG_on on the residual magnetic torque ', ...
                       'branch, before summing torques.']);
            end
            P.w0 = readVector(wInput.Value,3,'w0');
            P.q0 = readVector(qInput.Value,4,'q0');
            duration = durationInput.Value;
            key = mat2str([duration,P.w0(:).',P.q0(:).', ...
                           double(checkGG.Value),double(checkMag.Value)],12);
            found = find(strcmp({cache.key},key),1);
            if ~isempty(found)
                D = cache(found).data;
                updateStatus({'Loaded cached simulation.', ...
                    sprintf('Duration: %.0f s | %d logged points.', ...
                    D.tEnd-D.tStart,numel(D.R.time)), ...
                    'Playback and scrubbing require no new run.'});
            else
                btnRun.Enable = 'off';
                updateStatus({sprintf('Simulating %s for %.0f seconds...',modelName,duration), ...
                    'Simulink runs synchronously before playback.', ...
                    'Your model file is not being overwritten.'});
                drawnow;
                if ~bdIsLoaded(modelName)
                    load_system(modelName);
                end
                simIn = Simulink.SimulationInput(modelName);
                simIn = simIn.setModelParameter( ...
                    'StopTime',num2str(duration), ...
                    'SignalLogging','on', ...
                    'SignalLoggingName','logsout', ...
                    'ReturnWorkspaceOutputs','on');
                % Temporary overrides only; the original slx is unchanged.
                vals = { ...
                    'r0',P.r0; 'v0',P.v0; 'mu',P.mu; ...
                    'w0',P.w0; 'q0',P.q0; ...
                    'qv0',P.q0(1:3); 'q40',P.q0(4); ...
                    'I',P.I; 'I_inv',P.I_inv; ...
                    'm_hat',P.m_hat; 'm_sat',P.m_sat; ...
                    'k',P.k; 'k_mag',P.k_mag; ...
                    'GG_on',double(checkGG.Value); ...
                    'MAG_on',double(checkMag.Value)};
                for z = 1:size(vals,1)
                    simIn = simIn.setVariable(vals{z,1},vals{z,2});
                end
                simOut = sim(simIn);
                logs = simOut.logsout;
                names = getElementNames(logs);
                fprintf('Logged signals: %s\n',strjoin(names,', '));
                D = processLogs(logs,Re);
                cache(end+1).key = key; %#ok<AGROW>
                cache(end).data = D;
                if numel(cache)>3
                    cache = cache(end-2:end);
                end
                updateStatus({'Simulation finished. Cached in this session.', ...
                    sprintf('%.0f s | all environmental vectors read from logs.',D.tEnd), ...
                    'Drag either 3D view to rotate; scroll to zoom.'});
            end
            btnRun.Enable = 'on';
            simTime = D.tStart;
            buildPlots();
            seek.Limits = [D.tStart D.tEnd];
            seek.Value = simTime;
            resetCamera();
            renderAt(simTime);
            onPlay();
        catch ME
            btnRun.Enable = 'on';
            updateStatus({'Simulation could not start:',ME.message});
            uialert(fig,ME.message,'CubeSat Dashboard');
        end
    end

    function buildPlots()
        % Completely rebuild only when the simulated dataset changes.
        cla(axOrbit);
        cla(axBody);
        cla(axRates);
        cla(axTorques);
        render = struct();
        hold(axOrbit,'on');
        axOrbit.Color = [0.982 0.988 0.997];
        axOrbit.XGrid = 'on'; axOrbit.YGrid = 'on'; axOrbit.ZGrid = 'on';
        [xs,ys,zs] = sphere(48);  % efficient for MATLAB Online
        surf(axOrbit,Re*xs,Re*ys,Re*zs, ...
            'EdgeColor','none','FaceColor',[0.13 0.38 0.69], ...
            'FaceLighting','gouraud','AmbientStrength',0.42, ...
            'DiffuseStrength',0.72);
        try
            camlight(axOrbit,'headlight');
        catch
        end
        % Grey dashed path = Simulink's logged trajectory, NOT an
        % independently calculated Kepler orbit. Short runs only show
        % their actual logged segment; no future path is fabricated.
        sampleIdx = unique(round(linspace(1,size(D.R.data,1), ...
            min(2500,size(D.R.data,1)))));
        plot3(axOrbit,D.R.data(sampleIdx,1), ...
            D.R.data(sampleIdx,2),D.R.data(sampleIdx,3),'--', ...
            'Color',[0.36 0.41 0.48],'LineWidth',1.8);
        render.trail = plot3(axOrbit,nan,nan,nan,'-', ...
            'Color',[1.00 0.42 0.08],'LineWidth',3.0);
        render.craft = hgtransform('Parent',axOrbit);
        buildSatellite(render.craft);
        render.marker = plot3(axOrbit,0,0,0,'o', ...
            'MarkerSize',13,'MarkerFaceColor',[1 0.76 0.21], ...
            'MarkerEdgeColor',[0.14 0.12 0.09],'LineWidth',1.4);
        render.craftLabel = text(axOrbit,0,0,0,' CubeSat', ...
            'FontWeight','bold','Color',[0.12 0.25 0.38]);
        render.orbitalAxes = addBodyAxes(render.craft,2.8,2.4);
        render.velocity = quiver3(axOrbit,0,0,0,0,0,0,0, ...
            'Color',[0.64 0.14 0.70],'LineWidth',1.7, ...
            'MaxHeadSize',0.9);
        title(axOrbit,'Simulink Logged Orbit / Spacecraft (mouse to rotate)');
        xlabel(axOrbit,'X_I (km)'); ylabel(axOrbit,'Y_I (km)');
        zlabel(axOrbit,'Z_I (km)');
        axis(axOrbit,'equal');
        axis(axOrbit,'vis3d');
        lim = max(7800,1.12*max(vecnorm(D.R.data,2,2)));
        axOrbit.XLim = [-lim lim];
        axOrbit.YLim = [-lim lim];
        axOrbit.ZLim = [-lim lim];
        axOrbit.XLimMode = 'manual';
        axOrbit.YLimMode = 'manual';
        axOrbit.ZLimMode = 'manual';
        camproj(axOrbit,'orthographic');

        hold(axBody,'on');
        axBody.Color = [0.982 0.988 0.997];
        axBody.XGrid = 'on'; axBody.YGrid = 'on'; axBody.ZGrid = 'on';
        buildSatellite(axBody);
        render.fixedAxes = addBodyAxes(axBody,2.65,2.2);
        render.rad = vectorArrow(axBody,[0.20 0.58 0.22]);
        render.B = vectorArrow(axBody,[0.03 0.48 0.85]);
        render.gg = vectorArrow(axBody,[0.72 0.11 0.62]);
        render.mag = vectorArrow(axBody,[0.97 0.47 0.02]);
        title(axBody,'Body-Frame Vectors (mouse to rotate)');
        xlabel(axBody,'X_B');ylabel(axBody,'Y_B');zlabel(axBody,'Z_B');
        axBody.XLim = [-3.2 3.2];
        axBody.YLim = [-3.2 3.2];
        axBody.ZLim = [-3.2 3.2];
        axBody.XLimMode = 'manual';
        axBody.YLimMode = 'manual';
        axBody.ZLimMode = 'manual';
        axis(axBody,'equal');
        axis(axBody,'vis3d');
        camproj(axBody,'orthographic');
        text(axBody,2.5,0,0,'X_B','Color',[0.83 0.12 0.11]);
        text(axBody,0,2.5,0,'Y_B','Color',[0.08 0.47 0.13]);
        text(axBody,0,0,2.5,'Z_B','Color',[0.11 0.27 0.79]);
        legend(axBody,[render.rad render.B render.gg render.mag], ...
            {'Earth radial','Magnetic field','Gravity gradient','Magnetic torque'}, ...
            'Location','southoutside','NumColumns',2);

        hold(axRates,'on');
        pT = D.plot.t;
        W = D.plot.w;
        plot(axRates,pT,W(:,1),'Color',[0.13 0.4 0.87],'LineWidth',1.25);
        plot(axRates,pT,W(:,2),'Color',[0.94 0.37 0.13],'LineWidth',1.25);
        plot(axRates,pT,W(:,3),'Color',[0.57 0.32 0.74],'LineWidth',1.25);
        ylabel(axRates,'rad/s');xlabel(axRates,'Simulation time (s)');
        title(axRates,'Body Angular Velocity');
        legend(axRates,{'\omega_x','\omega_y','\omega_z'}, ...
            'Location','northeast','NumColumns',3);
        grid(axRates,'on');
        render.cursorW = xline(axRates,D.tStart,'k--','LineWidth',1.2);

        hold(axTorques,'on');
        T = D.plot;
        plot(axTorques,pT,T.gg,'Color',[0.75 0.17 0.62],'LineWidth',1.3);
        plot(axTorques,pT,T.mag,'Color',[0.97 0.43 0.05],'LineWidth',1.3);
        plot(axTorques,pT,T.tot,'Color',[0.08 0.38 0.44],'LineWidth',1.3);
        xlabel(axTorques,'Simulation time (s)');
        ylabel(axTorques,'Torque magnitude (nN m)');
        title(axTorques,'Logged Environmental Disturbances');
        legend(axTorques,{'|T_{gg}|','|T_{mag}|','|T_{dist}|'}, ...
            'Location','northeast','NumColumns',3);
        grid(axTorques,'on');
        render.cursorT = xline(axTorques,D.tStart,'k--','LineWidth',1.2);
        visibilityChanged();
        drawnow;
    end

    function resetCamera(varargin)
        if isempty(D),return;end
        activeCam = camDrop.Value;
        if strcmp(activeCam,'Orbit overview')
            view(axOrbit,-43,38);
            camtarget(axOrbit,[0 0 0]);
            direction = [cosd(38)*cosd(-43), cosd(38)*sind(-43), sind(38)];
            campos(axOrbit,40000*direction);
            camva(axOrbit,30);
            % Orbit view: keep Earth centered, not re-centered every tick.
        else
            p = atTime(D.R,simTime);
            view(axOrbit,-35,25);
            camtarget(axOrbit,p(:).');
            camva(axOrbit,30);
            camdist = 4500;
            off = [1.1 -1 0.65];off = off/norm(off)*camdist;
            campos(axOrbit,p+off);
        end
        view(axBody,37,23);
        camtarget(axBody,[0 0 0]);
        campos(axBody,[9 -10 7]);
        camva(axBody,35);
        drawnow limitrate;
    end

    function changeCamera(~,~)
        resetCamera();
    end

    function zoomCamera(factor)
        % Zoom by moving the camera along its existing target direction.
        if isempty(D),return;end
        target = camtarget(axOrbit);
        pos = campos(axOrbit);
        campos(axOrbit,target+factor*(pos-target));
        drawnow limitrate;
    end

    function visibilityChanged(varargin)
        if isempty(D) || isempty(fieldnames(render)),return;end
        set([render.rad render.B render.gg render.mag], ...
            'Visible',onOff(showVectors.Value));
        set(render.orbitalAxes,'Visible',onOff(showAxes.Value));
        set(render.fixedAxes,'Visible',onOff(showAxes.Value));
        set(render.trail,'Visible',onOff(showTrail.Value));
        drawnow limitrate;
    end

    function refreshPlots()
        if isempty(D) || ~isfield(render,'cursorW'),return;end
        switch plotWindow.Value
            case 'Full run'
                span = D.tEnd-D.tStart;
            case 'Around +/- 600 s'
                span = 1200;
            otherwise
                span = 240;
        end
        if span >= (D.tEnd-D.tStart)
            a = D.tStart; b = D.tEnd;
        else
            a = max(D.tStart,simTime-span/2);
            b = min(D.tEnd,a+span);
            a = max(D.tStart,b-span);
        end
        xlim(axRates,[a b]);
        xlim(axTorques,[a b]);
    end

    function renderAt(requestedTime)
        if isempty(D) || ~isfield(render,'craft') || ~isvalid(fig)
            return;
        end
        simTime = max(D.tStart,min(D.tEnd,requestedTime));
        p = atTime(D.R,simTime);
        v = atTime(D.V,simTime);
        w = atTime(D.W,simTime);
        % Read the ACTUAL Simulink signals. No environmental or orbital
        % equations are evaluated inside this dashboard.
        q = atTime(D.Q,simTime);           % raw quaternion, not normalized
        rb = atTime(D.RB,simTime);         % logged r_b
        B_b = atTime(D.BB,simTime);        % logged B_b
        gg = atTime(D.TGG,simTime);        % logged T_gg
        mg = atTime(D.TMAG,simTime);       % logged T_mag

        % Rendering-only quaternion-to-matrix conversion; do not
        % renormalize q, since that could hide an invalid Simulink result.
        A = dcmFromQuaternion(q);

        % Large, obvious spacecraft icon at the actual orbital position.
        bodyScaleKm = 210;
        render.craft.Matrix = [bodyScaleKm*A.' p(:);0 0 0 1];
        render.marker.XData = p(1);
        render.marker.YData = p(2);
        render.marker.ZData = p(3);
        render.craftLabel.Position = p(:).'+[220 220 220];
        vDir = v(:)/max(norm(v),eps);
        set(render.velocity,'XData',p(1),'YData',p(2), ...
            'ZData',p(3),'UData',750*vDir(1), ...
            'VData',750*vDir(2),'WData',750*vDir(3));

        % Only ever redraw the actual traveled segment of the logged path.
        % A sparse time trail avoids overloading MATLAB Online graphics.
        tTrail = linspace(D.tStart,simTime, ...
            max(2,min(1000,ceil((simTime-D.tStart)/4))));
        rTrail = interp1(D.R.time,D.R.data,tTrail,'linear');
        set(render.trail,'XData',rTrail(:,1), ...
            'YData',rTrail(:,2),'ZData',rTrail(:,3));

        % Follow camera tracks translation but preserves the user's
        % mouse-rotated direction/distance instead of resetting the view.
        if strcmp(activeCam,'Follow CubeSat')
            prevTarget = camtarget(axOrbit);
            deltaCam = campos(axOrbit)-prevTarget;
            camtarget(axOrbit,p(:).');
            campos(axOrbit,p(:).'+deltaCam);
        end

        % Body view: unit radial arrow, and separately scaled others.
        Bscale = 2.3/max(D.Bmax,1e-15);
        ggScale = 2.3/max(D.ggMax,1e-16);
        mgScale = 2.3/max(D.magMax,1e-16);
        setArrow(render.rad,2.3*rb);
        setArrow(render.B,Bscale*B_b);
        setArrow(render.gg,ggScale*gg);
        setArrow(render.mag,mgScale*mg);

        render.cursorW.Value = simTime;
        render.cursorT.Value = simTime;
        refreshPlots();
        if ~seekDragging
            seek.Value = simTime;
        end
        clockLabel.Text = sprintf('%.0f / %.0f s',simTime,D.tEnd);
        % Display-only scalar quantities from raw logged vectors.
        qnorm2 = sum(q.^2);
        flag = '';
        if abs(qnorm2-1)>1e-3
            flag = '  |  WARNING: q not unit length';
        end
        info.Text = sprintf(['t %.0fs  |  altitude %.1f km  |  ', ...
            '|w| %.3f rad/s  |  |B| %.2f uT  |  q^Tq %.8f%s'], ...
            simTime,norm(p)-Re,norm(w),norm(B_b)*1e6,qnorm2,flag);
        drawnow limitrate;
    end

    function onPlay(varargin)
        if isempty(D),return;end
        if simTime >= D.tEnd
            renderAt(D.tStart);
        end
        if playing,return;end
        playing = true;
        btnPlay.Text = 'Playing...';
        lastTick = tic;
        if isempty(playTimer) || ~isvalid(playTimer)
            playTimer = timer('ExecutionMode','fixedSpacing', ...
                'Period',0.05,'BusyMode','drop', ...
                'TimerFcn',@onTick);
        end
        if strcmp(playTimer.Running,'off')
            start(playTimer);
        end
    end

    function onPause(varargin)
        playing = false;
        if isvalid(fig),btnPlay.Text = 'Play';end
        if ~isempty(playTimer) && isvalid(playTimer) && ...
                strcmp(playTimer.Running,'on')
            stop(playTimer);
        end
    end

    function onTick(~,~)
        if ~playing || isempty(D) || ~isvalid(fig),return;end
        dt = toc(lastTick);
        lastTick = tic;
        switch speedDrop.Value
            case '1x', multiplier=1;
            case '10x', multiplier=10;
            case '100x', multiplier=100;
            case '1000x', multiplier=1000;
            otherwise, multiplier=5000;
        end
        nextTime = min(D.tEnd,simTime+dt*multiplier);
        renderAt(nextTime);
        if nextTime >= D.tEnd
            onPause();
        end
    end

    function onSeek(~,~)
        onPause();
        renderAt(seek.Value);
    end

    function onSeekChanging(~,evt)
        onPause();
        seekDragging = true;
        renderAt(evt.Value);
        seekDragging = false;
    end

    function seekBy(delta)
        if isempty(D),return;end
        onPause();
        renderAt(simTime+delta);
    end

    function onStart(~,~)
        if isempty(D),return;end
        onPause();renderAt(D.tStart);
    end

    function onEnd(~,~)
        if isempty(D),return;end
        onPause();renderAt(D.tEnd);
    end

    function onClose(~,~)
        try
            onPause();
            if ~isempty(playTimer) && isvalid(playTimer)
                delete(playTimer);
            end
        catch
        end
        delete(fig);
    end
end

% ================================ HELPERS ================================
function value = baseVar(name,defaultValue)
try
    if evalin('base',sprintf('exist(''%s'',''var'')',name))
        value = evalin('base',name);
        return;
    end
catch
end
value = defaultValue;
end

function str = vecText(x)
str = strtrim(sprintf('%.9g ',x(:)));
end

function x = readVector(str,n,label)
str = regexprep(char(str),'[\[\],;]',' ');
x = sscanf(str,'%f');
if numel(x)~=n || any(~isfinite(x))
    error('Enter %s as %d finite numbers (comma or space separated).',label,n);
end
if strcmp(label,'q0') && norm(x)<eps
    error('Initial quaternion cannot be zero.');
end
end

function yn = onOff(tf)
if tf,yn='on';else,yn='off';end
end

function found = hasGainVariable(modelName,variable)
found = false;
try
    blocks = find_system(modelName,'LookUnderMasks','all', ...
        'FollowLinks','on','BlockType','Gain');
    for k = 1:numel(blocks)
        expr = strtrim(get_param(blocks{k},'Gain'));
        if strcmp(expr,variable)
            found=true;return;
        end
    end
catch
end
end

function D = processLogs(ds,Re)
% The ONLY source of physics is the returned Simulink Dataset.
% Require all ten logged signals; fail instead of silently substituting
% magnetic, gravity-gradient, or orbital calculations in MATLAB.
D.R     = readVectorLog(ds,'r',3);
D.V     = readVectorLog(ds,'r_dot = v',3);
D.W     = readVectorLog(ds,'omega',3);
D.Q     = readVectorLog(ds,'q',4);
D.RB    = readVectorLog(ds,'r_b',3);
D.BI    = readVectorLog(ds,'B_I',3);
D.BB    = readVectorLog(ds,'B_b',3);
D.TGG   = readVectorLog(ds,'T_gg',3);
D.TMAG  = readVectorLog(ds,'T_mag',3);
D.TDIST = readVectorLog(ds,'T_dist',3);
allLogs={D.R,D.V,D.W,D.Q,D.RB,D.BI,D.BB,D.TGG,D.TMAG,D.TDIST};
starts=cellfun(@(z)z.time(1),allLogs);
ends=cellfun(@(z)z.time(end),allLogs);
D.tStart=max(starts);
D.tEnd=min(ends);
if D.tStart>=D.tEnd
    error('The ten logged signals have no overlapping time interval.');
end

% Sample only for the performance of the plotting layer. These values
% are interpolated FROM logged signals, never generated from equations.
N=min(3000,max(450,ceil((D.tEnd-D.tStart)/1.5)));
t=linspace(D.tStart,D.tEnd,N).';
w=interp1(D.W.time,D.W.data,t,'linear');
tgg=interp1(D.TGG.time,D.TGG.data,t,'linear');
tmag=interp1(D.TMAG.time,D.TMAG.data,t,'linear');
tdist=interp1(D.TDIST.time,D.TDIST.data,t,'linear');
D.plot.t=t;
D.plot.w=w;
D.plot.gg=vecnorm(tgg,2,2)*1e9;
D.plot.mag=vecnorm(tmag,2,2)*1e9;
D.plot.tot=vecnorm(tdist,2,2)*1e9;
D.Bmax=max(vecnorm(D.BB.data,2,2));
D.ggMax=max(vecnorm(D.TGG.data,2,2));
D.magMax=max(vecnorm(D.TMAG.data,2,2));
D.altInitial=norm(D.R.data(1,:))-Re;
end

function log = readVectorLog(ds,name,n)
names=getElementNames(ds);
if ~any(strcmp(names,name))
    error('Missing signal "%s". Logged signals: %s', ...
        name,strjoin(names,', '));
end
el = ds.getElement(name);
ts = el.Values;
if ~isa(ts,'timeseries')
    error('Logged signal %s is not a timeseries.',name);
end
log.time = double(ts.Time(:));
y = squeeze(double(ts.Data));
if size(y,1)==numel(log.time) && size(y,2)==n
    log.data = y;
elseif size(y,2)==numel(log.time) && size(y,1)==n
    log.data = y.';
else
    error('Signal %s shape %s; expected Nx%d.',name,mat2str(size(y)),n);
end
[log.time,ind] = unique(log.time,'stable');
log.data = log.data(ind,:);
end

function x = atTime(log,t)
x = interp1(log.time,log.data,t,'linear','extrap');
x = x(:);
end

function A=dcmFromQuaternion(q)
% Display-only transform using the RAW Simulink quaternion. Do not
% normalize it and mask model errors; q^Tq is shown in the header.
q=q(:);
a=q(1);b=q(2);c=q(3);d=q(4);
% Inertial --> body, matched to dot(qv)=0.5*(q4*w+qv cross w).
A=[a*a-b*b-c*c+d*d, 2*(a*b+c*d), 2*(a*c-b*d);
   2*(a*b-c*d),-a*a+b*b-c*c+d*d,2*(b*c+a*d);
   2*(a*c+b*d),2*(b*c-a*d),-a*a-b*b+c*c+d*d];
end

function lines=addBodyAxes(parent,L,lineWidth)
% RGB lines, same body coordinates, returned for visibility control.
colors=[0.90 0.12 0.13;0.10 0.65 0.20;0.11 0.35 0.90];
lines=gobjects(3,1);
for k=1:3
    vec=zeros(1,3);vec(k)=L;
    lines(k)=line('Parent',parent,'XData',[0 vec(1)], ...
        'YData',[0 vec(2)],'ZData',[0 vec(3)], ...
        'LineWidth',lineWidth,'Color',colors(k,:));
end
end

function h=vectorArrow(ax,color)
h=quiver3(ax,0,0,0,0,0,0,0,'Color',color, ...
    'LineWidth',2.7,'MaxHeadSize',0.9);
end

function setArrow(h,v)
v=v(:);
set(h,'UData',v(1),'VData',v(2),'WData',v(3));
end

function buildSatellite(parent)
% Presentation geometry is enlarged in orbital view via hgtransform.
V=[-1 -.55 -.4;1 -.55 -.4;1 .55 -.4;-1 .55 -.4; ...
   -1 -.55 .4;1 -.55 .4;1 .55 .4;-1 .55 .4];
F=[1 2 3 4;5 6 7 8;1 2 6 5;2 3 7 6;3 4 8 7;4 1 5 8];
patch('Parent',parent,'Vertices',V,'Faces',F, ...
    'FaceColor',[0.79 0.82 0.87],'FaceAlpha',0.95, ...
    'EdgeColor',[0.10 0.15 0.23],'LineWidth',0.8);
panels={[-.95 .57 0;.95 .57 0;.95 2.2 0;-.95 2.2 0], ...
        [-.95 -2.2 0;.95 -2.2 0;.95 -.57 0;-.95 -.57 0]};
for k=1:2
    patch('Parent',parent,'Vertices',panels{k},'Faces',[1 2 3 4], ...
        'FaceColor',[0.05 0.23 0.53], ...
        'EdgeColor',[0.05 0.13 0.23],'LineWidth',0.8);
end
end
