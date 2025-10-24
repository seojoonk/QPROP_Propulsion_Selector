%% ------------------------------------------------------------------------
% PLOT OUTPUT
% Generates two subplots: Static Thrust vs Throttle and Thrust Efficiency vs Throttle
%% ------------------------------------------------------------------------

% Define common plot settings
LineWidth = 2;   % Line width for plot lines
LabelFont = 16;  % Font size for axis labels
AxisFont  = 14;  % Font size for axis ticks

%% ------------------------------------------------------------------------
% FIRST PLOT: Static Thrust vs Throttle
%% ------------------------------------------------------------------------
subplot(1,2,1)  % Create first subplot (1 row, 2 columns, first plot)
hold on          % Hold on to overlay multiple plots

% Plot thrust (converted to grams) vs throttle
plot(Throttle, [Output.Thrust]/9.81e-3, 'LineWidth', LineWidth)

% Plot reference line (dashed red) at 3000/4 grams
plot(Throttle, Throttle*0 + 3000/4, '--r')

% Label axes
xlabel('Throttle','FontSize',LabelFont)
ylabel('Thrust (grams)','FontSize',LabelFont)

% Set font size for axes ticks
set(gca,'FontSize',AxisFont)

% Add plot title
title('Static Thrust','FontSize',LabelFont)

% Set axis limits
xlim([0 inf]) 
ylim([0 inf])

% Turn on grid
grid on

%% ------------------------------------------------------------------------
% SECOND PLOT: Thrust Efficiency vs Throttle
%% ------------------------------------------------------------------------
subplot(1,2,2)  % Create second subplot
hold on

% Compute thrust efficiency in grams/Watt
ThrustEfficiency = [Output.Thrust] ./ ([Output.Current] .* [Output.Voltage] * 9.81e-3);

% Plot thrust efficiency vs throttle
plot(Throttle, ThrustEfficiency, 'LineWidth', LineWidth)

% Plot vertical line at throttle limit
plot([ThrottleLimit, ThrottleLimit], [0 max(ThrustEfficiency)], '--r')

% Label axes
xlabel('Throttle','FontSize',LabelFont)
ylabel('Thrust Efficiency (grams/W)','FontSize',LabelFont)

% Set font size for axes ticks
set(gca,'FontSize',AxisFont)

% Add plot title
title('Thrust ''Efficiency''','FontSize',LabelFont)

% Set axis limits
xlim([0 inf])
ylim([0 inf])

% Turn on grid
grid on

% Bring figure window to front
shg
