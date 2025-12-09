% Transform the data from previous study to a ModelRDM
% Have to first determine what adjectives to use, take them out, and them
% correlate them.

%% Load data
base_dir = 'C:\frolichs\perpatt\perpatt_analysis\RSA\modelRDMs\';
load([base_dir 'adjective_lists.mat'], 'adj125')
load([base_dir 'ML_TRAIT_125_bot_v1.mat'], 'TRAIT_125_bot')
load([base_dir 'adjectives&info.mat'], 'adjectives_40')

%% Get the indices for the adjectives we need
adjInd = zeros(40,1);
for iAdj = 1:40
    if iAdj == 27
        adjInd(iAdj) = 56;
    else
        adjInd(iAdj) = find(strcmp(adjectives_40{iAdj}, adj125));
    end
end

%% Take the right adjectives out of the big matrix and correlate them
recode_125 = TRAIT_125_bot;
recode_125(41:80,:) = 9 - recode_125(41:80,:);

allItems = TRAIT_125_bot(adjInd,:);
perleRDM = 1 - corr(allItems','rows','pairwise');

allItemsRecode = recode_125(adjInd,:);
perleRecodeRDM = 1 - corr(allItemsRecode','rows','pairwise');

% Comparison with other RDMs in: perpatt_compareDataAndModel.m