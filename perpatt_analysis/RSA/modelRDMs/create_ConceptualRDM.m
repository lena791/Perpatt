% Create the conceptual RDMS
%% Settings
base_dir = 'C:\frolichs\perpatt\perpatt_analysis\RSA';
load([base_dir '\modelRDMs\adjectives&info.mat'],'adj_info')

% Big 5 RDM
% Because the factors are not ordered nicely it has to be done like this
modB5 = zeros(40);
for iBig = 1:5
    modB5 = modB5 + ((repmat(adj_info(:,2) == iBig,1,40) + repmat(adj_info(:,2)' == iBig,40,1)) == 2);
end
rdmBig5   = 1-modB5;

% Add a sorted Big 5 so we can also sort the ratings this way
adj_info_sort = sortrows(adj_info,2);
% modB5 = zeros(40);
% for iBig = 1:5
%     modB5 = modB5 + ((repmat(adj_info_sort(:,2) == iBig,1,40) + repmat(adj_info_sort(:,2)' == iBig,40,1)) == 2);
% end

% Positive and Negative traits
rdmPosNeg = repelem(1-eye(2),20,20);