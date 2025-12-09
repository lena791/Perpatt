% For comparing scanner ratings (averaged over the 5 runs) with the
% behavioral ratings (both Self and Other)

%% Settings
nPar = 32;
nBlk = 5;
dir_beha = 'C:\frolichs\perpatt\perpatt_behavioral';

%% Get scanner ratings
allRate = zeros(40,5,32,2); % Items, Participants, Sessions, Self/Other
allAvg  = zeros(40,32,2);
for iPar = 1:nPar
    % Self and Other
    for iWho = 1:2
        for iBlock = 1:nBlk
            filename_sub = [dir_beha '\PP_data_sub_' num2str(iPar) '_ses_'...
                num2str(iBlock) '\PP_data_sub_' num2str(iPar) '_ses_' num2str(iBlock)];
            out          = load(filename_sub);
            % Column 5 is self (1) and other (2) ratings
            getItem = out.d.data(:,5) == iWho;
            % Column 8 is yes (1) and no (2)
            item    = out.d.data(getItem,[4,8]);
            item    = sortrows(item,1);
            % Transform from yes (1) and no (2) to yes (1) and no (0)
            allRate(:,iBlock,iPar,iWho) = ~(item(:,2)-1);
        end
        allAvg(:,iPar,iWho) = mean(allRate(:,:,iPar,iWho),2);
    end
end

%% Load behavioral ratings
load('C:\frolichs\perpatt\perpatt_analysis\RSA\modelRDMs\self_other_rate_all_participants.mat')
close all; fh1 = figure; hold on
scatDif = [30, 70];
allCorr = zeros(32,2); % Participants, self/other
% Calculate the correlations
for iWho = 1:2
    rate = self_rate_rev;
    if iWho == 2; rate = othr_rate_rev; end
    for iPar = 1:32
        allCorr(iPar, iWho) = corr(allAvg(:,iPar,iWho),rate(:,iPar));
    end
end

boxplot(allCorr); title('Correlation between avg. scanner answers and behavioral ratings')
scatX = (randi(scatDif,1,64)/100) + repelem([0,1],32);
scatter(scatX,[allCorr(:,1);allCorr(:,2)]); xticklabels({'Self', 'Other'})
ylim([min(allCorr,[],'all')*1.1,max(allCorr,[],'all')*1.1]); xlim([.2, 2.2])
ylabel('Pearson correlation')
[~,p,~,stats] = ttest(allCorr(:,1),0);
text(.25,-.35, ['ttest(' num2str(stats.df) ') = ' num2str(stats.tstat) ', p = ' num2str(round(p,4))])

[~,p,~,stats] = ttest(allCorr(:,2),0);
text(1.25,-.35, ['ttest(' num2str(stats.df) ') = ' num2str(stats.tstat) ', p = ' num2str(round(p,4))])

%% Compare behavioral correlation with neural pattern correlation across sessions
% As a second analysis I can compare it with behavioral ratings
% Get neural data correlations (self, other)
load('C:\frolichs\perpatt\perpatt_analysis\RSA\dataRDMs\dataSessCorr-self-other_mPFC.mat')
lowTri = logical(tril(ones(5),-1));
% Calc correlations from answers and compare
getCorr = zeros(32,2);
for iWho = 1:2
    for iPar = 1:32
        ansCorr = corr(allRate(:,:,iPar,iWho));
        neuCorr = dataSessCorr{iPar}(:,:,iWho);
        % Correlate Neural with answer correlations
%         getCorr(iPar,iWho) = corr(neuCorr(lowTri), ansCorr(lowTri));
        getCorr(iPar,iWho) = atanh(corr(neuCorr(lowTri), ansCorr(lowTri)));
    end
end

fh2 = figure; hold on
boxplot(getCorr); title('Correlations between answers and neural activity correlations over 5 sessions')
scatX = (randi(scatDif,1,64)/100) + repelem([0,1],32);
scatter(scatX,[getCorr(:,1);getCorr(:,2)]); xticklabels({'Self', 'Other'})
ylim([min(getCorr,[],'all')*1.1,max(getCorr,[],'all')*1.1]); xlim([.2, 2.2])
ylabel('Pearson correlation')
[~,p,~,stats] = ttest(getCorr(:,1),0);
text(.25,-.65, ['ttest(' num2str(stats.df) ') = ' num2str(stats.tstat) ', p = ' num2str(round(p,4))])

[~,p,~,stats] = ttest(getCorr(:,2),0);
text(1.25,-.65, ['ttest(' num2str(stats.df) ') = ' num2str(stats.tstat) ', p = ' num2str(round(p,4))])

%% Simple check to see if ratings make sense
fh3 = figure; colormap(viridis); fh3.Position = [333,678,907,420];
pNames = {'Self-ratings', 'Other-ratings'};
for i = 1:2
    subplot(1,2,i); imagesc(allAvg(:,:,i)); colorbar; title(pNames{i})
    yticks([11, 31]); yticklabels({'Positive','Negative'}); ytickangle(90)
    xlabel('Participants'); ylabel('Items')

    % Calculate proportion of answers with either 0 or 1. To see consistency
    propor = sum(allAvg(:,:,i) == 1 | allAvg(:,:,i) == 0,'all') / (40*32);
    disp(['Consistency ' pNames{i} ': ' num2str(propor)])
end
