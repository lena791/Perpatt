%% RSA script
% Settings
clear;
clc;
base_dir = 'E:\New data\perpatt\perpatt_analysis\RSA';
addpath(genpath('E:\New data\perpatt\rsatoolbox-1'))
roi_names = {'rself-other_mPFC','ratl_ho', 'rmtg_ho','monopoly_mPFC', 'mPFC',  'rprecuneus_ho', 'rpcc_ho', 'racc_ho', 'tpj_10' };

% Load model RDMs
load([base_dir '\modelRDMs\modelRDM.mat'])
load([base_dir '\modelRDMs\expl_simi_rate_fixed.mat'])
load([base_dir '\modelRDMs\perleRDM.mat'])
load([base_dir '\modelRDMs\perleRecodeRDM.mat'])
load([base_dir '\modelRDMs\explicit_avg_median.mat'])
load([base_dir '\modelRDMs\openaiRDM.mat'])

% These are the conceptual RDMs
%modelRDM.big5     = rdmBig5;

% These are the calculated model RDMs
modelRDM.perle = perleRDM;
modelRDM.perleRec = perleRecodeRDM;
modelRDM.expl_avg_median = sym_median_matrix;
modelRDM.openai = openaiRDM;

fNames   = fieldnames(modelRDM);
nMods    = length(fNames);
modNames = {'Perle', 'Perle-Recode', 'Explicit-Averaged', 'Openai'};
clearvars('selfRDMrev','othrRDMrev','selfRDM','othrRDM','explRDM','rdmBig5','rdmExpAvg','combRDM','simi_rate')

% Bonferroni corrected alpha value
alphaVal = 0.05/nMods;

scatDif = [50 70];
whoName = {'Self-Ratings','Other-Ratings'};
boxCol = [
    0      0.4470 0.7410   % blue
    0.8500 0.3250 0.0980   % reddish
    0.9290 0.6940 0.1250   % yellow
    0.4940 0.1840 0.5560   % purple
];
subIdx  = [2 3 7 8; 4 5 9 10];

% Load data RDMs
for iRoi = 1:2
    dataROI  = roi_names{iRoi};
    load([base_dir '\dataRDMs\dataRDM-' dataROI '.mat'])
    
    %% Run over the specified ROI with different statistical modalities
    lowTri  = logical(tril(ones(40),-1));
    % Pearson's R & Kendall's Tau
    [compPea, compKen, compSpe, compPerm, oriVal] = deal(zeros(2,nMods,32));
    % Permutation
    nPerm   = 1000;
    permVal = zeros(nPerm,2,nMods,32);
    
    % Iterates over self and other data RDMs
    for iWho = 1:2
        for iMod = 1:length(fNames)
            model = modelRDM.(fNames{iMod});
            for iPar = 1:32
                data = dataRDM{iWho,iPar};
                dataPar = data(lowTri);
                
                % The explicit model is different for each participant
                if iMod == 6; getPar = iPar; else;  getPar = 1; end
                takeMod = model(:,:,getPar);
                modTri  = takeMod(lowTri);
                
                % Kendall
                compKen(iWho,iMod,iPar) = rsa.stat.rankCorr_Kendall_taua(dataPar,modTri);
                % Spearman
                compSpe(iWho, iMod, iPar) = corr(dataPar, modTri, type='Spearman');
            end
        end
    end


    
    %% Plotting only one modality (Spearman)
    fig = figure;
    fig.Position = [832,657,900,611];
    for iWho = 1:2
        roiIdx = [1 2];
        if iWho == 2; roiIdx = [3 4]; end
        sIdx = subIdx(iRoi, roiIdx);
        subplot(2,1,iWho)
       
        hold on; 
        subtitle(whoName{iWho})
        plot = boxplot(squeeze(compSpe(iWho,:,:))',"colors",boxCol);
        set(plot, 'LineWidth', 1);
        xlim([0.4 nMods+0.4])  
        ylabel('Spearman')

        for iMod = 1:nMods
            scatter((randi(scatDif,1,32)/100)+(iMod-1), squeeze(compSpe(iWho,iMod,:)), 30, boxCol(iMod,:));
            [~,p,~,stats] = ttest(squeeze(compSpe(iWho,iMod,:)),0,'Tail','both','alpha',alphaVal);

            if p >= alphaVal
                text(iMod,-.085,'n.s.')
            elseif p <= alphaVal/50
                text(iMod,-.085,'***')
            elseif p <= alphaVal/5
                text(iMod,-.085,'**')
            else
                text(iMod,-.085,'*')
            end
        end
        ylim([-.115, .115]); 
        xticklabels(modNames);
        set(gca, 'FontSize', 13)
        
    end
end
