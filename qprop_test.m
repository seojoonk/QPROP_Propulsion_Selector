outputfile     = 'LastRun.dat';
propfile = 'APC16x6E';
motorfile = 'Scorpion_HK-4540-400KV';

target_v = target.velocity;
target_T = target.thrust;

rpmstart=  5000%rpm.start;  
rpmend = 10000%rpm.end;
rpmstep = 1000;

Voltagestart=5;
Voltageend=33.5;
Voltagestep=1;


%% Define fluid properties in qcon.def file
qcon=[1.225 1.78E-5 340]; % [Density, Viscoity, Speed of Sound}
fileID = fopen('qcon.def','w');
fprintf(fileID,'%d \n' ,qcon);
fclose(fileID);
clear fileID qcon

command = 'cd';

system(command);

%velocity = 

%commandStr = sprintf('qprop.exe %s %s %g %g',propfile,motorfile,velocity,rpm);


%input is in vel RPM Volt Dbeta 
%commandstring = ['qprop.exe ',propfile,' ',motorfile,'  ',string(target_v),'  ',string(rpmstart),',',string(rpmend),'/1000  ',string(batvoltage),'  0 >',outputfile,'.dat'];


commandstring = sprintf('qprop.exe %s %s %d 0 %d,%d,%d 0 >%s',propfile,motorfile,target_v,Voltagestart,Voltageend,Voltagestep, outputfile);

%disp('commandstring: ')
%fprintf(commandstring);

fprintf('running: %s, %s\n',propfile,motorfile);

status = system(commandstring);

run_results=importdata([outputfile],' ',17);


vel      = run_results.data(:,1);
rpm    = run_results.data(:,2);
dBeta    = run_results.data(:,3);
T    = run_results.data(:,4);
Q    = run_results.data(:,5);
Pshaft    = run_results.data(:,6);
volts    = run_results.data(:,7);
amps    = run_results.data(:,8);
effmot  = run_results.data(:,9);
effprop    = run_results.data(:,10);
adv    = run_results.data(:,11);
ct    = run_results.data(:,12);
cp    = run_results.data(:,13);
DV    = run_results.data(:,14);
eff    = run_results.data(:,15);
Pelec    = run_results.data(:,16);
Pprop    = run_results.data(:,17);
cl_avg    = run_results.data(:,18);
cd_avf    = run_results.data(:,19);


optimal = (rpmend-rpmstart)/rpmstep; 
flag=0;

for i =1: length(vel)

    if T(i) > target_T
        optimal = i;
        flag=1;
        break;
    end
end

Output.propfile = propfile;
Output.motorfile = motorfile;
Output.vel = vel(optimal);
Output.rpm = rpm(optimal);
Output.dBeta = dBeta(optimal);
Output.T = T(optimal);
Output.Q = Q(optimal);
Output.Pshaft = Pshaft(optimal);
Output.volts = volts(optimal);
Output.amps = amps(optimal);
Output.effmot = effmot(optimal);
Output.effprop = effprop(optimal);
Output.adv = adv(optimal);
Output.ct = ct(optimal);
Output.cp = cp(optimal);
Output.DV = DV(optimal);
Output.eff = eff(optimal);
Output.Pelec = Pelec(optimal);
Output.Pprop = Pprop(optimal);
Output.cl_avg = cl_avg(optimal);
Output.cd_avf = cd_avf(optimal);
Output.flag = flag;

%delete([outputfile]);

%{
fprintf('Here is the result at optimal velocity %d m/s:\n',target_v);

fprintf('  vel: %.2f\n', vel(optimal));
fprintf('  rpm: %.2f\n', rpm(optimal));
fprintf('  dBeta: %.2f\n', dBeta(optimal));
fprintf('  T: %.2f\n', T(optimal));
fprintf('  Q: %.2f\n', Q(optimal));
fprintf('  Pshaft: %.2f\n', Pshaft(optimal));
fprintf('  volts: %.2f\n', volts(optimal));
fprintf('  amps: %.2f\n', amps(optimal));
fprintf('  effmot: %.2f\n', effmot(optimal));
fprintf('  effprop: %.2f\n', effprop(optimal));
fprintf('  adv: %.2f\n', adv(optimal));
fprintf('  ct: %.6f\n', ct(optimal));
fprintf('  cp: %.6f\n', cp(optimal));
fprintf('  DV: %.2f\n', DV(optimal));
fprintf('  eff: %.2f\n', eff(optimal));
fprintf('  Pelec: %.2f\n', Pelec(optimal));
fprintf('  Pprop: %.2f\n', Pprop(optimal));
fprintf('  cl_avg: %.2f\n', cl_avg(optimal));
fprintf('  cd_avf: %.2f\n', cd_avf(optimal));

%}