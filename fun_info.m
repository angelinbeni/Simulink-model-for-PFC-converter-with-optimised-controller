
function [lowerbound,upperbound,dimension,fitness] = fun_info(F)
switch F
    case 'optimizePID'
        fitness = @PIDObjective;
        lowerbound=0.1;
        upperbound=500;
        dimension=3;
        
      
end
end
% F1
