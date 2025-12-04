function [Best_score, Best_pos, Convergence_curve] = EGO(SearchAgents, Max_iter, lb, ub, dim, fobj)
% Sobel Sequnced Eel and Grouper Optimizer (EGO)
% SearchAgents - swarm size
% Max_iter - maximum iterations
% lb, ub - lower and upper bounds (scalar or vector)
% dim - problem dimension
% fobj - fitness function handle

% Initialize population
Positions = init(SearchAgents, dim, ub, lb);
Fitness = zeros(SearchAgents,1);

% Evaluate initial fitness
for i=1:SearchAgents
    Fitness(i) = fobj(Positions(i,:));
end
[Best_score, bestIdx] = min(Fitness);
Best_pos = Positions(bestIdx,:);

Convergence_curve = zeros(1, Max_iter);

% Parameter 'a' linearly decreasing from 2 to 0 (exploration to exploitation)
a_init = 2;

for t=1:Max_iter
    % Update coefficient 'a'
    a = a_init * (1 - t/Max_iter);
    
    % Starvation rate (0 to 100 linearly increasing)
    starvation_rate = 100 * (t/Max_iter);
    
    % For each agent
    for i=1:SearchAgents
        % Position of random agent (not i)
        rand_idx = i;
        while rand_idx == i
            rand_idx = randi(SearchAgents);
        end
        X_rand = Positions(rand_idx,:);
        
        % Generate random coefficients
        r1 = rand(1,dim);
        r2 = rand(1,dim);
        
        C1 = 2 * a * r1 - a;           % vector of size dim in [-a, a]
        C2 = 2 * r2;                   % vector of size dim in [0, 2]
        
        % Exploration phase: grouper search
        % Eq (1): update position with X_rand and C1, C2
        new_pos_grouper = X_rand + C1 .* (Positions(i,:) - C2 .* X_rand);
        
        % If fitness improves, accept new position for grouper
        f_new_grouper = fobj(new_pos_grouper);

        if f_new_grouper < Fitness(i)
            Positions(i,:) = new_pos_grouper;
            Fitness(i) = f_new_grouper;
            % Update global best if improved
            if f_new_grouper < Best_score
                Best_score = f_new_grouper;
                Best_pos = new_pos_grouper;
            end
        end
    end
    
    % Signal to moray eels phase
    for i=1:SearchAgents
        r4 = 100 * rand();
        if r4 <= starvation_rate
            % moray eel moves proportionally to grouper (best solution)
            Positions(i,:) = C2 .* Best_pos;
            
            % Boundaries check
            Positions(i,:) = max(Positions(i,:), lb);
            Positions(i,:) = min(Positions(i,:), ub);
            
            % evaluate fitness
            Fitness(i) = fobj(Positions(i,:));
            if Fitness(i) < Best_score
                Best_score = Fitness(i);
                Best_pos = Positions(i,:);
            end
        else
            % moray eel random position reset if not convinced
            Positions(i,:) = rand(1,dim) .* (ub - lb) + lb;
            Fitness(i) = fobj(Positions(i,:));
            if Fitness(i) < Best_score
                Best_score = Fitness(i);
                Best_pos = Positions(i,:);
            end
        end
    end
    
    % Cooperative attack on prey (exploitation phase)
    for i=1:SearchAgents
        % randomly choose p to decide position update formula
        p=random('uniform',0,1);
        
        r3 = C1(1); % use first element of C1 as random scalar (or generate new if preferred)
        
        % eel position = moray eel position
        X_eel = Positions(i,:);
        % prey position = global best
        X_prey = Best_pos;
        % grouper position = current position
        X_grouper = Positions(i,:);
        
        % Eq (10) spiral simulation
        X1 = exp(r3)*sin(2*pi*r3).*abs(C1) .* abs(X_eel - X_prey) + X_eel;
        
        % Eq (11) grouper position update
        X2 = X_grouper + C1 .* abs(X_grouper - X_prey);
        
        if p < 0.5
            X_new = (0.8 * X1 + 0.2 * X2) / 2;
        else
            X_new = (0.2 * X1 + 0.8 * X2) / 2;
        end
        
        % Bound check
        X_new = max(X_new, lb);
        X_new = min(X_new, ub);
        
        % Evaluate fitness
        f_new_attack = fobj(X_new);
        
        % Update if better
        if f_new_attack < Fitness(i)
            Positions(i,:) = X_new;
            Fitness(i) = f_new_attack;
            
            if f_new_attack < Best_score
                Best_score = f_new_attack;
                Best_pos = X_new;
            end
        end
    end
    
    Convergence_curve(t) = Best_score;
    
    fprintf('Iteration %d: Best fitness = %g\n', t, Best_score);
end
end
