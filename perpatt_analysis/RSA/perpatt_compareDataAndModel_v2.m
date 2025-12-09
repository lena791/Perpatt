%% Compare the previously created Data and Model RDMs
% Settings

base_dir = 'D:\New data\perpatt\perpatt_analysis\RSA';
% Add the rsa toolbox directory
addpath(genpath('D:\New data\perpatt\rsatoolbox-1'))

% Load data RDMs
dataROI  = 'self-other_mPFC';
load([base_dir '\dataRDMs\dataRDM-' dataROI '.mat'])

% Load model RDMs
load([base_dir '\modelRDMs\modelRDM.mat'])
load([base_dir '\modelRDMs\expl_simi_separate.mat'])
load([base_dir '\modelRDMs\perleRDM.mat'])
% These are the calculated model RDMs
modelRDM.explicit = simi_rate;
modelRDM.perle    = perleRDM;
% These are the conceptual RDMs
modelRDM.big5     = rdmBig5;

fNames = fieldnames(modelRDM);
nMods  = length(fNames);
clearvars('selfRDMrev','othrRDMrev','selfRDM','othrRDM','explRDM','rdmBig5','rdmPosNeg','combRDM','simi_rate')
% Bonferroni corrected alpha value
alphaVal = 0.05/nMods;

scatDif = [30 70];
statMod = {'compPea','compKen','compPerm'};
statNam = {'Pearson','Kendall','Permutation'};
whoName = {'Self-Ratings','Other-Ratings'};
boxCol  = [0 .447 .741; .85 .325 .098; .929 .694 .125; .494 .184 .556; .466 .674 .188; .301 .745 .933; .635 .078 .184];

%% Run over the specified ROI with different statistical modalities
lowTri  = logical(tril(ones(40),-1));
% Pearson's R & Kendall's Tau
[compPea, compKen, compPerm, oriVal] = deal(zeros(2,nMods,32));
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
            if iMod == 5; getPar = iPar; else;  getPar = 1; end
            takeMod = model(:,:,getPar);
            modTri  = takeMod(lowTri);
            
            % Pearson (Have to Fisher Z transform the Pearson's R values)
%             compPea(iWho,iMod,iPar) = atanh(corr(dataPar,modTri));
            % Kendall
            compKen(iWho,iMod,iPar) = rsa.stat.rankCorr_Kendall_taua(dataPar,modTri);
            % Permutation (Takes whole RDM)
%             [oriVal(iWho,iMod,iPar), permVal(:,iWho,iMod,iPar)] = calcPermutation(data,takeMod,nPerm,'Regular');
            % Subtract permutated baseline from the original correlation
%             compPerm(iWho,iMod,iPar) = atanh(oriVal(iWho,iMod,iPar)) - mean(permVal(:,iWho,iMod,iPar));
        end
    end
end


%% Plotting only one modality (Kendall)
% fh4 = figure; fh4.Position = [56,524,700,508];
sgtitle(strrep(dataROI,'_',' '))
for iWho = 1:2
    subplot(2,1,iWho); hold on; title(whoName{iWho})
    boxplot(squeeze(compKen(iWho,:,:))',"colors",boxCol);
    ylabel('Kendall''s Tau')
    for iMod = 1:nMods
        scatter((randi(scatDif,1,32)/100)+(iMod-1),squeeze(compKen(iWho,iMod,:)));
        % Statistics (Kendall's Tau)
        [~,p,~,stats] = ttest(squeeze(compKen(iWho,iMod,:)),0,'Tail','right','alpha',alphaVal);

        if p >= alphaVal
            text(iMod,-.1,'n.s.')
        elseif p <= alphaVal
            text(iMod,-.1,'*')
        else
            text(iMod,-.1,'**')
        end
    end
    ylim([-.15, .2]); xticklabels(fNames);
end
