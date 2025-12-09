% calcSim
% Function that calculates a Euclidean distance matrix based on input x,y coordinates
function simMat = calcSim(x,y)
% Check if lengths are the same
if length(x) ~= length(y)
    error('Lengths of input x & y should be the same')
end

%% Settings
coordL = length(x);
simMat = zeros(coordL);

% Create all possibilities to check
col = tril(repmat(1:coordL,coordL,1),-1);
row = tril(repmat([1:coordL]',1,coordL),-1); %#ok<NBRAK>

pair = [reshape(row,coordL^2,1), reshape(col,coordL^2,1)];
pair(pair(:,1) == 0, :) = [];

%% Calc Euclidean distance for every pair
for iC = 1:length(pair)
    simMat(pair(iC,1),pair(iC,2)) = sqrt( ( x(pair(iC,1)) - x(pair(iC,2)) )^2 + ( y(pair(iC,1)) - y(pair(iC,2)) )^2 );
end

% Make it symmetrical
% simMat = simMat + simMat';