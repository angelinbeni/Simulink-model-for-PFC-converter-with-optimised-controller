function J = PIDObjective(x)
    assignin('base', 'Kp', x(1));
    assignin('base', 'Ki', x(2));
    assignin('base', 'Kd', x(3));
    global sim_name

    % try
        out = sim(sim_name, 'StopTime', '0.1', 'SimulationMode', 'normal', 'SaveOutput', 'on');
      J=(out.e)/1e4; % itae error
      
end
