% Optimally tuned PID controller based AC to DC PFC
% Algorithm used _ EEL and Group Optimization [Fitness - minimizaion of ITAE]
clc;
clear;
close all;
warning off;
global sim_name                             %make simulink file name global to be used in other functions
SearchAgents=2;                             % Choose the number of search agents
Fun_name='optimizePID';                     % Objective is to optimize PID
sim_name='modell.slx';                      % simulink name
Max_iterations=20;                          % Set the maximum iterations
[lowerbound,upperbound,dimension,fitness]=fun_info(Fun_name);   % define parameters
% Call the algorithm
[Best_score,Best_pos,Conv_curve]=EGO(SearchAgents,Max_iterations,lowerbound,upperbound,dimension,fitness);
fprintf('Optimized Parameters:\n');         % Display the Best PID gains
fprintf('Kp = %.4f, Ki = %.4f, Kd = %.4f \n', Best_pos);
% Run the simulation with final optimized params
open_system(sim_name)
out=sim('modell.slx', 'StopTime', '1', 'SimulationMode', 'normal', 'SaveOutput', 'on');
% Display results
% Convergence curve
figure;
plot(Conv_curve,'-r','LineWidth',2);
xlabel('Number of iterations')
ylabel('fitness')
set(gca,'fontweight','bold','fontname','Times')
print('Convergence','-djpeg','-r600')

% Input current and voltage
figure('Position',[100, 100, 800, 250]);
plot(out.iin.time,out.iin.signals.values,'-b','linewidth',2);hold on
plot(out.vin.time,out.vin.signals.values,'-r','linewidth',2);hold on
legend('Current(A)','Voltage(V)')
xlabel('Time(sec)')
ylabel('Voltage(V), Current(A)')
set(gca,'fontweight','Bold','fontname','Times')
grid on
print('Voltage_current_in','-djpeg','-r600')

% Output voltage
figure('Position',[100, 100, 800, 250]);
plot(out.vout.time,out.vout.signals.values,'-r','linewidth',2);hold on
xlabel('Time(sec)')
ylabel('Voltage(V)')
set(gca,'fontweight','Bold','fontname','Times')
grid on
print('Voltage_current_out','-djpeg','-r600')