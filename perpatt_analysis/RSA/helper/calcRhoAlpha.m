% Based on the function from the RSA Python toolbox
% https://rsatoolbox.readthedocs.io/en/latest/_modules/rsatoolbox/rdm/compare.html#compare_rho_a
% Added functionality to calculate the regular Spearman Rho

%% Returns the Rho (Alpha)
function rho = calcRhoAlpha(vec1, vec2, varargin)

% Check sizes of RDMs
if size(vec1,1) ~= size(vec2,1) || size(vec1,2) ~= size(vec2,2)
    error('RDM sizes should be the same')
end
% Get the lower triangles for each RDM (based on indices)
indLen = size(vec1);

if nargin > 2 && strcmpi(varargin{1}, 'Regular')
    % Just calculate the regular Spearman rho
    rho = corr(vec1,vec2,'type','Spearman');
else % Calculate the new Rho Alpha
    % Rank the vectors
    vec1 = rankVectors(vec1);
    vec2 = rankVectors(vec2);
    
    % Subtract the mean
    v1 = vec1 - mean(vec1);
    v2 = vec2 - mean(vec2);
    
    % Calculate Spearmans Rho Alpha
    rho = (v1'*v2) / ((indLen^3)-indLen)*12;
end