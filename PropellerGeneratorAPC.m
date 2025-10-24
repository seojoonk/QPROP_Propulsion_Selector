clc; close all;

%% ------------------------------------------------------------------------
% PROCESS_PROPELLER_DATA.M
% Reads propeller performance file, converts units, computes twist angle,
% and saves Station (cm), Chord (cm), and Twist (beta) into a new file.
%% ------------------------------------------------------------------------

% Specify input propeller file
filename = '18x10E-PERF.PE0';  % Change this to the actual file path
fileID = fopen(filename, 'r');

% Check if file opened successfully
if fileID == -1
    error('Failed to open the file.');
end

%% ------------------------------------------------------------------------
% Skip header lines to reach data section
% Header length varies, so look for marker '(IN)' that indicates column units
first_line = fgetl(fileID);
[propname, ~] = strtok(first_line);   % Extract propeller name from first line
propname = ['APC' propname];          % Prefix with 'APC' for output naming

% Skip lines until '(IN)' is found
while ~feof(fileID)
    line = fgetl(fileID);
    if contains(line, '(IN)')
        break;
    end
end

% Skip the next blank line(s) before actual data
while ~feof(fileID)
    line = fgetl(fileID);
    if isempty(line)
        break;
    end
end

%% ------------------------------------------------------------------------
% Initialize arrays to store propeller geometry data
station        = [];
chord          = [];
twist          = [];
pitch_quoted   = [];
pitch_LETE     = [];
pitch_prather  = [];

%% ------------------------------------------------------------------------
% Read data from file
while ~feof(fileID)
    line = fgetl(fileID);
    
    % Stop if we encounter a blank line
    if isempty(line)
        break;
    end
    
    % Parse numeric values from the line
    data = sscanf(line, '%f %f %f %f %f %f %f %f');
    
    % Store relevant columns
    station       = [station; data(1)];
    chord         = [chord; data(2)];
    pitch_quoted  = [pitch_quoted; data(3)];
    pitch_LETE    = [pitch_LETE; data(4)];
    pitch_prather = [pitch_prather; data(5)];
end

% Close input file
fclose(fileID);

%% ------------------------------------------------------------------------
% Convert units from inches to centimeters
station_cm = station * 2.54;
chord_cm   = chord * 2.54;

% Compute twist angle beta in degrees using Prather method
beta = atan(pitch_prather ./ (pi .* station)) * (180/pi);

%% ------------------------------------------------------------------------
% Combine the data into a matrix for writing
output_data = [station_cm, chord_cm, beta];

% Open output file
output_filename = propname;
fileID = fopen(output_filename, 'w');

% Write propeller name and basic parameters
propline = [propname '\n\n']; 
fprintf(fileID, propline);
fprintf(fileID, ' 2\t ! Nblades [ R ]\n\n');
fprintf(fileID, ' 0.65  6.25  ! CL0   CL_a\n');
fprintf(fileID, ' -0.5  1.6   ! CLmin   CLmax\n\n');
fprintf(fileID, ' 0.013  0.050  0.015 0.85  !  CD0    CD2u   CD2l   CLCD0\n'); 
fprintf(fileID, ' 175000  -0.4              !  REref  REexp\n\n');
fprintf(fileID, ' 0.01    0.01     1.0  !  Rfac   Cfac   Bfac  \n'); 
fprintf(fileID, ' 0.0     0.0      0.0  !  Radd   Cadd   Badd  \n\n');

% Write headers for geometry data
fprintf(fileID, '# r    chord    beta\n');

% Write propeller geometry data to file
for i = 1:length(station_cm)
    fprintf(fileID, '%.4f\t%.4f\t%.4f\n', station_cm(i), chord_cm(i), beta(i));
end

% Close output file
fclose(fileID);

% Notify user
disp(['Data written to ', output_filename]);

% Optional plotting code (commented)
% r_R = station./7;
% plot(r_R, beta);
