%% Get dataRDM (ParFor because it's fun)
dataRDMAll = zeros(80,80,32);
avgBeta=cell(1,32);
calcDataRDM_parfor

%% Get the modelRDM's
create_modelRDM

%% Compare data and model RDM's (use Spearman for now)
compRDMs = zeros(32, 6);
for iSub = 1:32
%     data40 = reshape(mean(cat(3,dataRDMAll(1:40,1:40,iSub),dataRDMAll(41:80,41:80,iSub)),3),40*40,1);
%     dataSelf = reshape(dataRDMAll(1:40,1:40,iSub),40^2,1);
%     dataOthr = reshape(dataRDMAll(41:80,41:80,iSub),40^2,1);
%     data80 = reshape(dataRDMAll(:,:,iSub),80*80,1);
    
    dataSelf = dataRDMAll(1:40,1:40,iSub);
    dataSelf = dataSelf(tril(dataSelf,-1) > 0);
    
    dataOthr = dataRDMAll(41:80,41:80,iSub);
    dataOthr = dataOthr(tril(dataOthr,-1) > 0);
    
    data40 = mean(cat(3,dataRDMAll(1:40,1:40,iSub),dataRDMAll(41:80,41:80,iSub)),3);
    data40 = data40(tril(data40,-1) > 0);
    
    data80 = dataRDMAll(:,:,iSub);
    data80 = data80(tril(data80,-1) > 0);
    
    % Only compare lower triangles?
    compRDMs(iSub,1) = corr(dataSelf, ModelRDM_RE.self,  'Type', 'Spearman');
    compRDMs(iSub,2) = corr(dataOthr, ModelRDM_RE.other, 'Type', 'Spearman');
    
    compRDMs(iSub,4) = corr(data40,   ModelRDM_RE.expli, 'Type', 'Spearman');
    compRDMs(iSub,5) = corr(data40,  ModelRDM_RE.PosNeg, 'Type', 'Spearman');
    
    % Big 5 re-order
    data = mean(cat(3,dataRDMAll(1:40,1:40,iSub),dataRDMAll(41:80,41:80,iSub)),3);
    dataB5 = data(dataRe(:,1),dataRe(:,1));
    dataB5(dataB5 == 0) = .1^5;
    dataB5 = dataB5(tril(dataB5,-1) > 0);
    compRDMs(iSub,6) = corr(dataB5, ModelRDM_RE.big5, 'Type', 'Spearman');

    compRDMs(iSub,3) = corr(data80, ModelRDM_RE.combi, 'Type', 'Spearman');
end

meanComp = mean(compRDMs);

%% Stats on results
% [h, p] = ttest(compRDMs(:,1)); % Christoph's suggestion, to just check with a t-test
pVals = zeros(6,1);
pVal = cell(6,1);

% Found in the RSA-toolbox
for iSign = 1:6
    [p_sig, h] = signrank(compRDMs(:,iSign),[],'alpha',0.05,'method','exact');
    if median(compRDMs(:,1)) > 0
        p_sig = p_sig/2;
    else
        p_sig = 1 - p_sig/2;
    end
    pVals(iSign) = p_sig;
    pVal{iSign} = ['p: ' num2str(p_sig)];
%     disp(['Model: ' num2str(iSign) '. Pval: ' num2str(p_sig) '. h: ' num2str(h)])
end

%% Calculating Noise Ceiling
% Upper Bound (1. calculate group average RDMs. 2. Correlate with indiv. RDMs
% Transformation for the Spearman
% b = reshape(dataRDMAll,80^2, 32);
meansUpper = zeros(32,1);
rank_trans   = tiedrank( reshape(dataRDMAll,80^2, 32) );
bestFit      = mean(rank_trans,2);

% Lower Bound
% Leave-one-out approach (1) Calc. group avg. without 1. 2) Corr. 1 with avg)
meansLower = zeros(32,1);

for iSub = 1:32
    meansUpper(iSub) = corr(bestFit, rank_trans(:,iSub), 'Type', 'Spearman');
    
    % Lower (leave-one-out)
    remRank = rank_trans;
    remRank(:,iSub) = [];
    remRank = mean(remRank,2);
    meansLower(iSub) = corr(remRank, rank_trans(:,iSub));
end
upperBound = mean(meansUpper);
lowerBound = mean(meansLower);

%% Plotting
SEM = std(compRDMsNzero)./sqrt(size(compRDMsNzero,2));
% figure; bar(meanComp)
% ylabel('RDM correlation')
% hold on

figure;  bar(meanComp); hold on; errorbar(1:6, meanComp, SEM, '.', 'LineWidth', 2);
ylabel('RDM correlation')

% Ceiling
x = [xlim, fliplr(xlim)];
y = [lowerBound, lowerBound, upperBound, upperBound];
patch(x,y, 'k', 'FaceAlpha', .3)

% pVals
xticklabels(pVal)
xtickangle(45)

% Model Labels
for iLab = 1:6
    text(iLab-.2, min(ylim)/2, modelFields{iLab})
end

title('dmPFC ROI')