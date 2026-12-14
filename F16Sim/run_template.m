function out = run_template(stopTime, paramScript)
%RUN_TEMPLATE Linearize, set controller parameters, simulate the template, plot.
%   out = run_template(stopTime, paramScript)
%   stopTime    simulation length in s (default 20, the template's own value)
%   paramScript name of your parameter script (default 'controller_params').
%               It is skipped, with a message, if it does not exist yet.
% Run it from the F16Sim folder.

if nargin < 1, stopTime = 20; end
if nargin < 2, paramScript = 'controller_params'; end

setup_f16;   % puts analysis/ on the path so FindF16Dynamics can be found

% Simulink reads trim_state, trim_control, ... from the BASE workspace, and
% FindF16Dynamics starts with 'clear'. Run both scripts in base so the
% variables land where the model looks for them.
evalin('base', 'FindF16Dynamics');
if exist(paramScript, 'file')
    evalin('base', paramScript);
else
    fprintf('No %s found, running with the template as it is.\n', paramScript);
end

out = sim('Controller_template', 'StopTime', num2str(stopTime));

plot_template_results(out);
end

function plot_template_results(out)
% Each log has its own time vector. All values are absolute (include trim).
yt = out.sim_outputs;        % true plant signals
ut = out.sim_inputs;         % actual thrust and surface deflections

figure('Name', 'Controller template run');
tiledlayout(4, 2);

nexttile; plot(yt.Time, yt.Data(:,3)); grid on;
ylabel('h (ft)');

nexttile; plot(yt.Time, yt.Data(:,7)); grid on;
ylabel('V (ft/s)');

nexttile; plot(yt.Time, rad2deg(yt.Data(:,4:6))); grid on;
ylabel('Euler angles (deg)'); legend('\phi', '\theta', '\psi', 'Location', 'best');

nexttile; plot(yt.Time, rad2deg(yt.Data(:,9))); grid on;
ylabel('\beta (deg)');

nexttile; plot(yt.Time, rad2deg(yt.Data(:,10:12))); grid on;
ylabel('Rates (deg/s)'); legend('p', 'q', 'r', 'Location', 'best');

nexttile; plot(yt.Time, yt.Data(:,15)); grid on;
ylabel('n_{cg,z}');

nexttile; plot(ut.Time, ut.Data(:,2:4)); grid on;
ylabel('Surfaces (deg)'); xlabel('Time (s)');
legend('\delta_e', '\delta_a', '\delta_r', 'Location', 'best');

nexttile; plot(ut.Time, ut.Data(:,1)); grid on;
ylabel('Thrust (lbf)'); xlabel('Time (s)');
end
