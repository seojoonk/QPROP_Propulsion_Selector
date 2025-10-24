function [Output] = qprop_runner_sj(propfile, motorfile, rpm, batvoltage, target)
%% ------------------------------------------------------------------------
% QPROP_RUNNER_SJ
% Runs a QPROP simulation for a given propeller and motor combination,
% then extracts the results at the target thrust.
%
% INPUTS:
%   propfile    - Propeller input file name (string)
%   motorfile   - Motor input file name (string)
%   rpm         - Struct with fields 'start' and 'end' for RPM range
%   batvoltage  - Battery voltage (Volts)
%   target      - Struct with fields 'velocity' (m/s) and 'thrust' (N)
%
% OUTPUT:
%   Output      - Struct containing key QPROP results at target thrust
%% ------------------------------------------------------------------------

% Output file used to store QPROP run results temporarily
outputfile = 'LastRun.dat';

% Extract target values
target_v = target.velocity;
target_T = target.thrust;

% Define RPM range for simulation
rpmstart = rpm.start;
rpmend   = rpm.end;
rpmstep  = 1000;  % Step size used for later optimal index calculation

% Voltage sweep range (not currently used in command string)
Voltagestart = 5;
Voltageend   = 33.5;
Voltagestep  = 1;

%% ------------------------------------------------------------------------
% Define fluid properties for QPROP
% qcon = [air density (kg/m^3), viscosity (Pa·s), speed of sound (m/s)]
qcon = [1.225 1.78E-5 340];
fileID = fopen('qcon.def','w');
fprintf(fileID, '%d \n', qcon);  % Write properties to file
fclose(fileID);
clear fileID qcon

%% ------------------------------------------------------------------------
% Run QPROP via system command
% Construct the command string to execute QPROP with given prop/motor and
% simulation parameters. The output is redirected to 'LastRun.dat'.
command = 'cd'; % Ensures current directory (not strictly needed)
system(command);

% Construct command string
commandstring = sprintf('qprop.exe %s %s %d %d,%d/1000 %d 0 >%s', ...
    propfile, motorfile, target_v, rpmstart, rpmend, batvoltage, outputfile);

% Display running combination
fprintf('running: %s, %s\n', propfile, motorfile);

% Execute QPROP
status = system(commandstring);

%% ------------------------------------------------------------------------
% Import and parse results from QPROP output file
run_results = importdata([outputfile], ' ', 17);  % Skip first 17 header lines

% Extract columns into separate variables for clarity
vel       = run_results.data(:,1);   % Airspeed (m/s)
rpm       = run_results.data(:,2);   % Motor RPM
dBeta     = run_results.data(:,3);   % Blade pitch angle change
T         = run_results.data(:,4);   % Thrust (N)
Q         = run_results.data(:,5);   % Torque (N·m)
Pshaft    = run_results.data(:,6);   % Shaft power (W)
volts     = run_results.data(:,7);   % Voltage (V)
amps      = run_results.data(:,8);   % Current (A)
effmot    = run_results.data(:,9);   % Motor efficiency
effprop   = run_results.data(:,10);  % Propeller efficiency
adv       = run_results.data(:,11);  % Advance ratio
ct        = run_results.data(:,12);  % Thrust coefficient
cp        = run_results.data(:,13);  % Power coefficient
DV        = run_results.data(:,14);  % Delta velocity
eff       = run_results.data(:,15);  % Total efficiency
Pelec     = run_results.data(:,16);  % Electrical power (W)
Pprop     = run_results.data(:,17);  % Propeller power (W)
cl_avg    = run_results.data(:,18);  % Average lift coefficient
cd_avf    = run_results.data(:,19);  % Average drag coefficient

%% ------------------------------------------------------------------------
% Find the first index where thrust exceeds target
optimal = (rpmend - rpmstart)/rpmstep;  % Default index if not reached
flag = 0;                               % Indicates if target reached

for i = 1:length(vel)
    if T(i) > target_T
        optimal = i;  % Store index where target thrust is reached
        flag = 1;     % Mark that target was achieved
        break;
    end
end

%% ------------------------------------------------------------------------
% Store relevant output in struct at optimal point
Output.propfile   = propfile;
Output.motorfile  = motorfile;
Output.vel        = vel(optimal);
Output.rpm        = rpm(optimal);
Output.dBeta      = dBeta(optimal);
Output.T          = T(optimal);
Output.Q          = Q(optimal);
Output.Pshaft     = Pshaft(optimal);
Output.volts      = volts(optimal);
Output.amps       = amps(optimal);
Output.effmot     = effmot(optimal);
Output.effprop    = effprop(optimal);
Output.adv        = adv(optimal);
Output.ct         = ct(optimal);
Output.cp         = cp(optimal);
Output.DV         = DV(optimal);
Output.eff        = eff(optimal);
Output.Pelec      = Pelec(optimal);
Output.Pprop      = Pprop(optimal);
Output.cl_avg     = cl_avg(optimal);
Output.cd_avf     = cd_avf(optimal);
Output.flag       = flag;  % 1 if target thrust achieved, 0 otherwise

%% ------------------------------------------------------------------------
% Cleanup temporary output file
delete([outputfile]);

end
