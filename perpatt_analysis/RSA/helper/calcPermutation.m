%% Permutation test of two different RDMs
% nPerm is the number of permutations
% Returns the original value and the permutated values uses the Spearman
% rho alpha as metric

%% Function
function [oriVal, permValues] = calcPermutation(rdm1,rdm2,nPerm,varargin)
% Permutate over the first RDM, keep the second one the same.
% First calculate the original value (not permuted) (will also check RDM sizes)

% Change the correlation metric to either use regular Spearman or the Rho Alpha version
if nargin > 3 && strcmpi(varargin{1},'regular')
    corrFun = 'Regular';
else
    corrFun = 'RhoAlpha';
end

% Get the lower triangles for each RDM (based on indices)
getInd = logical(tril(ones(size(rdm1)),-1));
% Get the vectors with values from lower triangle only
vec1   = rdm1(getInd);
vec2   = rdm2(getInd);
indLen = length(vec1);

oriVal     = calcRhoAlpha(vec1, vec2, corrFun);
permValues = zeros(1,nPerm);
reverseStr = '';

for iPerm = 1:nPerm
    % Permutate the vectors
    permVec1 = vec1(randperm(indLen));
    permVec2 = vec2(randperm(indLen));

    permValues(iPerm) = calcRhoAlpha(permVec1, permVec2,corrFun);

    % Show a progress bar
    percentDone = 100 * iPerm / nPerm;
    msg = sprintf('Permutations percent done: %3.1f', percentDone); %Don't forget this semicolon
    fprintf([reverseStr, msg]);
    reverseStr = repmat(sprintf('\b'), 1, length(msg));
end
disp(' ')
disp('All permutations calculated')