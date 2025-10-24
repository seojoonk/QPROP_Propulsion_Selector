clear; clc;  % Clear workspace and command window

% -------------------------------------------------------------------------
% STEP 1: Identify propeller and motor data files in the current directory
% -------------------------------------------------------------------------

% Get a list of all files in the current folder
fileList = dir;

% Initialize empty cell arrays to store filenames
proplist = {};   % For propeller files (start with 'APC')
motorlist = {};  % For motor files (start with 'Scorpion')

% Loop through all files in the directory
for i = 1:length(fileList)
    % Check if the file is not a folder and starts with 'APC'
    if ~fileList(i).isdir && startsWith(fileList(i).name, 'APC')
        proplist{end+1} = fileList(i).name;  % Add prop file to list
    end
    
    % Check if the file is not a folder and starts with 'Scorpion'
    if ~fileList(i).isdir && startsWith(fileList(i).name, 'Scorpion')
        motorlist{end+1} = fileList(i).name; % Add motor file to list
    end
end

% Convert cell arrays to string arrays for easier handling
proplist = string(proplist);
motorlist = string(motorlist);

% -------------------------------------------------------------------------
% STEP 2: Define test parameters and constraints
% -------------------------------------------------------------------------

rpm.start = 5000;       % Starting RPM for motor test
rpm.end = 10000;        % Ending RPM for motor test
batvoltage = 32.0;      % Battery voltage (Volts)
target.velocity = 25;   % Desired airspeed (m/s)
target.thrust = 60;     % Target thrust (N)
currentlimit = 100;     % Maximum allowable current (Amps)

% -------------------------------------------------------------------------
% STEP 3: Run initial test with first prop-motor combination
% -------------------------------------------------------------------------

propfile = string(proplist(1));
motorfile = string(motorlist(1));

% Run QPROP simulation (custom function) for this combination
output = qprop_runner_sj(propfile, motorfile, rpm, batvoltage, target);

% Initialize valid outputs list
validcount = 1;
validoutputs = struct(output);

% -------------------------------------------------------------------------
% STEP 4: Evaluate all propeller and motor combinations
% -------------------------------------------------------------------------

for propfile = proplist
    for motorfile = motorlist
        propfile = string(propfile);
        motorfile = string(motorfile);
        
        % Run QPROP analysis for current combination
        output = qprop_runner_sj(propfile, motorfile, rpm, batvoltage, target);
        
        % Check if the result is valid (flag == 1) and within current limit
        if output.flag == 1 && output.amps <= currentlimit
            validoutputs(validcount) = output;  % Store valid result
            validcount = validcount + 1;        % Increment counter
        end
    end
end

% -------------------------------------------------------------------------
% STEP 5: Sort and export valid results
% -------------------------------------------------------------------------

% Convert struct array to table for sorting
T = struct2table(validoutputs);

% Sort by efficiency ('eff') in ascending order
sorted_T = sortrows(T, 'eff');

% Convert sorted table back to struct
validoutputs = table2struct(sorted_T);

% Write valid combinations to CSV file for record
writetable(struct2table(validoutputs), 'ValidPackages.csv');
