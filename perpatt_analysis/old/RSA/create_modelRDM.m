% Create model RDM's
% General file where model RDM's are created

%% Based on participant similarity ratings
% Already calculated just reordering and taking lower triangle in these maps
% load('/projects/crunchie/frolichs/perpatt/perpatt_analysis/behavioral/beha_simil.mat')
load('C:\frolichs\perpatt\perpatt_analysis\behavioral\beha_simil.mat')
% 
% % Self Ratings on traits (40x40)
% ModelRDM.self = 1-tril(Simi.self,-1);
% 
% % Other Ratings on traits (40x40)
% ModelRDM.other = 1-tril(Simi.othr,-1);
% 
% % Combination of self & other (before correlating) (80x80)
% ModelRDM.combi = 1-tril(Simi.comb,-1);
% 
% % Explicit Similarity ratings (40x40)
% ModelRDM.expli = 1-tril(Simi.expl,-1);


% Self Ratings on traits (40x40)
ModelRDM.self = 1 - Simi.self;
ModelRDM_RE.self = ModelRDM.self(tril(ModelRDM.self,-1) > 0);

% Other Ratings on traits (40x40)
ModelRDM.other = 1 - Simi.othr;
ModelRDM_RE.other = ModelRDM.other(tril(ModelRDM.other,-1) > 0);

% Combination of self & other (before correlating) (80x80)
ModelRDM.combi = 1 - Simi.comb;
ModelRDM_RE.combi = ModelRDM.combi(tril(ModelRDM.combi,-1) > 0);

% Explicit Similarity ratings (40x40)
ModelRDM.expli = Simi.expl/7;
% ModelRDM_RE.expli = ModelRDM.expli(tril(ModelRDM.expli,-1) > 0);
ModelRDM_RE.expli = Simi.expl(Simi.expl > 0);

%% Categorical models
% load('/projects/crunchie/frolichs/perpatt/perpatt_analysis/behavioral/adjectives&info.mat')
% load('C:\frolichs\perpatt\perpatt_analysis\behavioral\adjectives&info.mat')
% Positive Negative
% ModelRDM.PosNeg = 1-tril([repmat(adj_info(:,3),1,20), repmat(adj_info(:,3)==0,1,20)],-1);
ModelRDM.PosNeg = 1 - [repmat(adj_info(:,3),1,20), repmat(adj_info(:,3)==0,1,20)];
pn = ModelRDM.PosNeg;
pn(pn == 0) = NaN;
ModelRDM_RE.PosNeg = pn(tril(pn,-1) ~= 0);
ModelRDM_RE.PosNeg(isnan(ModelRDM_RE.PosNeg)) = 0;

% Big-5 (Isn't nicely ordered) Re-order the data or make this one 'messy'?
% Re-order the dataRDM
dataRe = sortrows(adj_info,2);
ModelRDM.big5 = zeros(40);
for iAdd = 1:5
    ModelRDM.big5 = ModelRDM.big5 + ((repmat(dataRe(:,2) == iAdd,1,40) + repmat((dataRe(:,2) == iAdd)',40,1)) == 2);
end
% ModelRDM.big5 = 1-tril(ModelRDM.big5,-1);
ModelRDM.big5 = 1 - ModelRDM.big5;
big5 = ModelRDM.big5;
big5(big5 == 0) = NaN;
ModelRDM_RE.big5 = big5(tril(big5,-1) ~= 0);
ModelRDM_RE.big5(isnan(ModelRDM_RE.big5)) = 0;

% Comparing modelRDMs
modelFields = fieldnames(ModelRDM);
numSub      = numSubplot(size(modelFields,1));
compModels  = zeros(size(modelFields,1));

for iRow = [1,2] %,4,5,6]
%     rowVal = reshape(ModelRDM.(modelFields{iRow}),40^2,1);
    rowVal = ModelRDM_RE.(modelFields{iRow});
    for iCol = [1,2] %,4,5,6]
%         compModels(iRow,iCol) = corr(rowVal,reshape(ModelRDM.(modelFields{iCol}),40^2,1), 'Type', 'Spearman');
        compModels(iRow,iCol) = corr(rowVal,ModelRDM_RE.(modelFields{iCol}), 'Type', 'Spearman');
    end
end
% compModels(3,:) = []; compModels(:,3) = [];

%% Plotting Model RDM's (more can be added)
figure
for iIm = 1:size(modelFields,1)
    subplot(numSub(1),numSub(2),iIm)
    imagesc(ModelRDM.(modelFields{iIm}))
    title(modelFields{iIm})
end

figure
imagesc(compModels); title('Correlation between modelRDMs'); colorbar
xticks(1:6); xticklabels(modelFields); yticks(1:6); yticklabels(modelFields)
