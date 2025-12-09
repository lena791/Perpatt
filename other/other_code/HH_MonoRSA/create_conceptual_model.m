%% Settings
base_dir = 'C:\frolichs\perpatt\other_code\HH_MonoRSA';
load([base_dir '\DATA_1\mono_adj_factors.mat'],'mono_adj_factors')

% Big 5 RDM
% Because the factors are not ordered nicely it has to be done like this
adj_len = length(mono_adj_factors);
modB5 = zeros(adj_len);
for iBig = 1:5
    modB5 = modB5 + ((repmat(mono_adj_factors == iBig,1,adj_len) + repmat(mono_adj_factors' == iBig,adj_len,1)) == 2);
end
rdmBig5mono = 1-modB5;

%% Create a model RDM for the absolute difference from the identity
load('C:\frolichs\perpatt\perpatt_analysis\RSA\modelRDMs\adjective_lists.mat', 'adj125')
% Take the first 80
adj80 = adj125(1:80);
adjLen = cellfun(@length,adj80);

adjLen_diff = repmat(adjLen,1,80) - repmat(adjLen',80,1);
adjLen_diff_abs = abs(adjLen_diff);

