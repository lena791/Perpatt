%% General Setup
subNum = 1:32;

Drc.base = 'C:\frolichs\perpatt';
Drc.beha = '\perpatt_behavioral';
dir_old = 'C:\frolichs\perpatt\perpatt_analysis\old\behavioral';
Drc.post = '\PP_post_sca_';
Drc.simi = '\PP_simi_sca_';

self_rate = zeros(40, subNum(end));
othr_rate = zeros(40, subNum(end));
comb_rate = zeros(80, subNum(end));
simi_rate = zeros(40,40, subNum(end));

load([dir_old, '\PP_adjectives_40.mat'], 'adjectives_80_to_40')

%% Loop over all participants
for iPar = subNum
    %% Calculate the explicit similarity ratings
    part = [Drc.simi, num2str(iPar)];
    dataSimi = load([Drc.base, Drc.beha, part, '\', part, '.mat'], 'd');
    
    rowStart = 2;
    for iCol = 1:39
        for iRow = rowStart:40
            simi_rate(iRow,iCol,iPar) = dataSimi.d.data{1}(dataSimi.d.data{1}(:,3) == iCol & dataSimi.d.data{1}(:,4) == iRow,5);
        end
        rowStart = rowStart + 1;
    end

    %% Get the self & other ratings
    part = [Drc.post, num2str(iPar)];
    dataRate = load([Drc.base, Drc.beha, part, '\', part '.mat'], 'd');
    
    self = sortrows(dataRate.d.data{1,1},3);
    self_rate(:,iPar) = self(logical(adjectives_80_to_40),4);
    
    othr = sortrows(dataRate.d.data{1,2},3);
    othr_rate(:,iPar) = othr(logical(adjectives_80_to_40),4);
    
    comb_rate(:,iPar) = [self_rate(:,iPar); othr_rate(:,iPar)];

end
% Reverse Score the items (last 20)
revScore = 8:-1:1;
revSelf = revScore(self_rate(21:end,:));
self_rate_rev = [self_rate(1:20,:); revSelf];

revOthr = revScore(othr_rate(21:end,:));
othr_rate_rev = [othr_rate(1:20,:); revOthr];

% Plot the self and other ratings

%% Pearson Correlation
selfRDM = 1 - corr(self_rate', 'rows', 'pairwise');
othrRDM = 1 - corr(othr_rate', 'rows', 'pairwise');
combRDM = 1 - corr(comb_rate', 'rows', 'pairwise');

selfRDMrev = 1 - corr(self_rate_rev', 'rows', 'pairwise');
othrRDMrev = 1 - corr(othr_rate_rev', 'rows', 'pairwise');

% Explicit similarity ratings
% Need to reverse code it (first normalize [0-1] then reverse)
meanExpl = mean(simi_rate,3);
% Add max score to the diagonal
meanExpl = meanExpl + (eye(40)*7);
% Normalize between 0 and 1
normExpl = (meanExpl - min(meanExpl,[],'all')) / (max(meanExpl,[],'all')-min(meanExpl,[],'all'));
% Create dissimilarity matrix
explRDM = 1 - normExpl;
% Make it symmetrical (needed for analysis later on)
explRDM = tril(explRDM)+tril(explRDM)';

%% Check how correlated ratings are among self and other
[selfCorr, othrCorr] = deal(zeros(size(subNum,2)));
for iRow = subNum
    for iCol = subNum
        selfCorr(iRow,iCol) = corr(self_rate_rev(:,iRow),self_rate_rev(:,iCol));
        othrCorr(iRow,iCol) = corr(othr_rate_rev(:,iRow),othr_rate_rev(:,iCol));
    end
end

selfLow = selfCorr(logical(tril(ones(32),-1)));
othrLow = othrCorr(logical(tril(ones(32),-1)));
sumStat = [mean(selfLow), std(selfLow), mean(othrLow), std(othrLow)];
[h,p,~,stats] = ttest(selfLow,othrLow);

fh1 = figure; fh1.Position = [213,622,1027,476]; colormap(viridis)
subplot(1,2,1); imagesc(selfCorr); title('Correlation among Self-Ratings'); 
xlabel('Participants'); ylabel('Participants'); 
text(20,5,{['mean: ' num2str(sumStat(1))],['SD: ' num2str(sumStat(2))]},'color',[.929 .694 .125],'FontSize',12,'FontWeight','bold')

subplot(1,2,2); imagesc(othrCorr); title('Correlation among Other-Ratings');
xlabel('Participants'); ylabel('Participants')
text(20,5,{['mean: ' num2str(sumStat(3))],['SD: ' num2str(sumStat(4))]},'color',[.929 .694 .125],'FontSize',12,'FontWeight','bold')

sgtitle(['Paired t-test t(' num2str(stats.df) ')= ' num2str(stats.tstat) ' , p = ' num2str(p)])

%% Principal Component Analysis on the self-ratings
% Needs the format observations x variables
[coeff,~,~,~,explained] = pca(self_rate_rev');
% Right now I only care about the % explained (use a Scree plot to visualise)
fh2 = figure; fh2.Position = [276,362,964,736]; subplot(2,2,1); hold on
bar(explained); plot(cumsum(explained)); ylim([0, 100]); 
ylabel('Variance Explained'); xlabel('Principal Components'); title('Self-Ratings')
subplot(2,2,2); imagesc(coeff'); colormap(viridis); xlabel('traits');
ylabel('Principal Components'); colorbar; title('Coefficients Self-Ratings')

[coeff,~,~,~,explained] = pca(othr_rate_rev');
subplot(2,2,3); hold on
bar(explained); plot(cumsum(explained)); ylim([0, 100]); 
ylabel('Variance Explained'); xlabel('Principal Components'); title('Other-Ratings')
subplot(2,2,4); imagesc(coeff'); colormap(viridis); xlabel('traits');
ylabel('Principal Components'); colorbar; title('Coefficients Other-Ratings')

%% Do the same but only take the first 5 components
[coeff,~,~,~,explained] = pca(self_rate_rev');
% Right now I only care about the % explained (use a Scree plot to visualise)
fh3 = figure; fh3.Position = [276,362,964,736]; subplot(2,2,1); hold on
bar(explained(1:5)); plot(cumsum(explained(1:5))); ylim([0, 70]); 
ylabel('Variance Explained'); xlabel('Principal Components'); 
title('Self-Ratings first 5 components'); xticks(1:5)
subplot(2,2,2); imagesc(coeff(:,1:5)'); colormap(viridis); xlabel('traits');
ylabel('Principal Components'); colorbar; title('First 5 coefficients Self-Ratings')


[coeff,~,~,~,explained] = pca(othr_rate_rev');
subplot(2,2,3); hold on
bar(explained(1:5)); plot(cumsum(explained(1:5))); ylim([0, 70]); 
ylabel('Variance Explained'); xlabel('Principal Components');
title('Other-Ratings first 5 components'); xticks(1:5)
subplot(2,2,4); imagesc(coeff(:,1:5)'); colormap(viridis); xlabel('traits');
ylabel('Principal Components'); colorbar; title('First 5 coefficients Other-Ratings')

%% Also want to do a PCA on the large online dataset that we have
load('C:\frolichs\other_code\PerLe_Stuff\ML_TRAIT_125_bot_v1.mat')
subSet = TRAIT_125_bot(1:80,1:101)';
[coeff,~,~,~,explained] = pca(subSet);
fh3 = figure; subplot(1,2,1); hold on
bar(explained); plot(cumsum(explained)); ylim([0, 100]);
ylabel('Variance Explained'); xlabel('Principal Components'); title('Online Self-Ratings (n=101)')
subplot(1,2,2); imagesc(coeff'); colormap(viridis); xlabel('traits');
ylabel('Principal Components'); colorbar; title('Coefficients Online Self-Ratings')

% subSet2 = TRAIT_125_bot(:,102:end)';
% [coeff,~,~,~,explained] = pca(subSet2,'Rows','pairwise');