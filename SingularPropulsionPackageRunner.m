clear; clc;  % Clear workspace and command window

%% ------------------------------------------------------------------------
% MOTOR-PROPELLER QPROP TEST
% This script runs a QPROP simulation for a single propeller-motor combination
% using defined RPM range, battery voltage, and target flight conditions.
%% ------------------------------------------------------------------------

% -------------------------------------------------------------------------
% Example propeller and motor lists (commented out for future batch runs)
% proplist = {'APC5x3E','APC5x4E-3',''};
% motorlist = {'Scorpion_HK5-4035-455KV', ...
%              'Scorpion_HK5-4035-535KV', ...
%              'Scorpion_HK5-4525-365KV', ...
%              ... % Additional motors can be added
%             };

% -------------------------------------------------------------------------
% Select propeller and motor for this run
propfile  = 'APC18x10E';                        % Propeller input file
motorfile = 'Scorpion_HKII_4525_450KV_ULTIMATE'; % Motor input file

% -------------------------------------------------------------------------
% Define simulation parameters
rpm.start = 5000;       % Starting RPM for simulation
rpm.end   = 10000;      % Ending RPM for simulation
batvoltage = 32.0;      % Battery voltage (Volts)

% Define target flight conditions
target.velocity = 25;   % Target airspeed (m/s)
target.thrust   = 60;   % Target thrust (N)

% Maximum allowed current for safety
currentlimit = 100;     % Amps

% -------------------------------------------------------------------------
% Run QPROP simulation for the selected propeller-motor combination
% Returns a struct 'output' with key results (thrust, RPM, efficiency, etc.)
output = qprop_runner_sj(propfile, motorfile, rpm, batvoltage, target);

% The variable 'output' can be used for further analysis, plotting, or filtering
