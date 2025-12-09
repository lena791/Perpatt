%% Compare the previously created Data and Model RDMs
% Settings
base_dir = 'D:\New data\perpatt\perpatt_analysis\RSA';
% Add the rsa toolbox directory
addpath(genpath('D:\New data\perpatt\rsatoolbox-1'))

%% Load data RDMs
dataROI  = 'self-other_mPFC';
% dataROI  = 'word_length_v1';
load([base_dir '\dataRDMs\dataRDM-' dataROI '.mat'])

%% Load model RDMs
load([base_dir '\modelRDMs\expl_simi_separate.mat'])
modelRDM.explicit = simi_rate;
fNames  = fieldnames(modelRDM);
avgExpl = mean(modelRDM.explicit,3);

clearvars('simi_rate')

%% Run over the specified ROI with different statistical modalities
lowTri  = logical(tril(ones(40),-1));
% Pearson's R & Kendall's Tau
[compPea, compKen, compPerm, oriVal] = deal(zeros(2,32,32));
peaAvg = zeros(2,32);
model = modelRDM.explicit;
avgExpl = avgExpl(lowTri);

% Iterates over self and other data RDMs
for iWho = 1:2
    for iPar = 1:32
        data = dataRDM{iWho,iPar};
        dataPar = data(lowTri);
        % Circular shift the data
        % Want the first to be original
        numShuf = circshift(1:32,-(iPar-1));

        peaAvg(iWho,iPar) = atanh(corr(dataPar,avgExpl));
        cnt = 1;
        for iShuf = numShuf
            takeMod = model(:,:,iShuf);
            modTri  = takeMod(lowTri); % Use lower triangle only
            % Pearson (Have to Fisher Z transform the Pearson's R values)
            compPea(iWho,iPar,cnt) = atanh(corr(dataPar,modTri));
            % Kendall
            compKen(iWho,iPar,cnt) = rsa.stat.rankCorr_Kendall_taua(dataPar,modTri);
            % Permutation (Takes whole RDM)
            % [oriVal(iWho,iMod,iPar), permVal(:,iWho,iMod,iPar)] = calcPermutation(data,takeMod,nPerm,'Regular');
            % % Subtract permutated baseline from the original correlation
            % compPerm(iWho,iMod,iPar) = atanh(oriVal(iWho,iMod,iPar)) - mean(permVal(:,iWho,iMod,iPar));
            cnt = cnt + 1;
        end
    end
end

%% Plotting
fh = figure; fh.Position = [680,356,1017,742];
whoName = {'Self-Ratings','Other-Ratings'};

for iWho = 1:2
    subplot(2,2,1+(iWho-1)*2)
    allSelf   = squeeze(compPea(iWho,:,:));
    matchSelf = allSelf(:,1);
    misSelf   = allSelf(:,2:32);
    misSelf   = misSelf(:);
    boxplot(allSelf); title(whoName{iWho});
    ylabel('Pearson R'); xlabel('Suffles'); xticks(1:4:32); xticklabels(1:4:32)
    
    subplot(2,2,2+(iWho-1)*2)
    group = [repmat({'No Shuffle'},32,1); repmat({'Shuffled'},32*31,1)];
    boxplot(allSelf,group); title([whoName{iWho} ', Shuffled grouped'])
    ylabel('Pearson R');
    [~,p,~,stats] = ttest2(matchSelf,misSelf); text(.5,min(matchSelf)*1.1,['Two Sample t-test(' num2str(stats.df) '), p = ' num2str(p)])
end

% [~,p,~,stats] = ttest(misSelf,0,'tail','right');

%% Plotting v2
fh2 = figure; fh2.Position = [40,678,1335,420];
names   = {'self','other'};
txtPosY = [-.1, -.16];
scatDif = [30 70];
txtPos  = [0.2,1.4];
groupGet = [1,32;33,1024];

for iWho = 1:2 % Self and Other
    allRate = squeeze(compPea(iWho,:,:));
    rateAll = allRate(:);
    % Groups
    boxGroup = [repmat({'self'},32,1);repmat({'self-shifted'},992,1)];
    subplot(1,2,iWho); hold on; boxplot(rateAll,boxGroup)
    ylim([min(rateAll)-.025,max(rateAll)+.025]);
    for iGrp = 1:2
        group = rateAll(groupGet(iGrp,1):groupGet(iGrp,2));
        scatter((randi(scatDif,1,length(group))/100)+(iGrp-1),group);
        [h,p,~,stats] = ttest(group,0,'Tail','right');
        text(txtPos(iGrp),txtPosY(iWho), ['ttest(' num2str(stats.df) ') = ' num2str(stats.tstat) ', p = ' num2str(round(p,4))])
    end
    ylabel('Pearson \rho')
    title(names{iWho})
end

%% Analsysis to compare the explicit ratings
explList = reshape(modelRDM.explicit,40^2,32);
explCorr = corr(explList);

% Compare these ratings with the self- and other-ratings correlations
load([base_dir '\modelRDMs\self_other_rate_all_participants.mat'])

selfCorr = corr(self_rate_rev);
othrCorr = corr(othr_rate_rev);

% Plot results
fh3 = figure; fh3.Position = [73,404,1350,694];
cl = [-.5 1]; % Make sure all plots have the same color axis (so they can be compared)
subplot(2,3,1); imagesc(explCorr); colormap(viridis); colorbar; caxis(cl)
title('Explicit')
subplot(2,3,2); imagesc(selfCorr); colorbar; caxis(cl); title('Self')
subplot(2,3,3); imagesc(othrCorr); colorbar; caxis(cl); title('Other')
sgtitle('Rating correlations among participants')

% Do some stats on these results (only use lower triangle)
botTri = logical(tril(ones(32),-1));
expl = explCorr(botTri);
self = selfCorr(botTri);
othr = othrCorr(botTri);

statVal = [mean(expl,'all'), std(expl,[],'all');...
    mean(self,'all'), std(self,[],'all');...
    mean(othr,'all'), std(othr,[],'all')];

subplot(2,3,4:6); hold on; boxplot([expl,self,othr]); ylabel('Pearson \rho');
ylim([-.7, 1.1])
xticklabels({'Explicit','Self','Other'});
whoName = {'expl','self','othr'};
for iWho = 1:3
    eval(['scatter((randi(scatDif,1,496)/100)+ ' num2str(iWho-1) ', ' whoName{iWho} ')']);
end
% Add lines with outcomes from ttests
[~,p,~,stats] = ttest(expl, self);
plot([1,2],[-.4,-.4],'k');
text(1.2,-.34,['ttest(' num2str(stats.df) ') = ' num2str(stats.tstat) ', p = ' num2str(round(p,4))])

[~,p,~,stats] = ttest(expl, othr);
plot([1,3],[-.5,-.5],'k');
text(1.8,-.44,['ttest(' num2str(stats.df) ') = ' num2str(stats.tstat) ', p = ' num2str(round(p,4))])

[~,p,~,stats] = ttest(self, othr);
plot([2,3],[-.6,-.6],'k');
text(2.2,-.54,['ttest(' num2str(stats.df) ') = ' num2str(stats.tstat) ', p = ' num2str(round(p,4))])

%% But since these explicit ratings are so related one would expect that 
% taking their average would still result in significant effects.
% Added the analysis in the loop above
fh4 = figure;
boxplot(peaAvg'); hold on
scatX = (randi(scatDif,1,64)/100) + repelem([0,1],32);
scatter(scatX,[peaAvg(1,:),peaAvg(2,:)])

[~,p,~,stats] = ttest(peaAvg(1,:),0,'tail','right');
text(.35,-.08,['ttest(' num2str(stats.df) ') = ' num2str(stats.tstat) ', p = ' num2str(round(p,4))])

[~,p,~,stats] = ttest(peaAvg(2,:),0,'tail','right');
text(1.55,-.08,['ttest(' num2str(stats.df) ') = ' num2str(stats.tstat) ', p = ' num2str(round(p,4))])

xlim([.2,2.5]); ylabel('Pearson \rho')
xticklabels({'Self','Other'}); title('Average Explicit ratings');