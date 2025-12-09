%% Explore the whole 125 item set of self and other ratings

%% Load the data
subNum   = 1:32;
Drc.base = 'C:\frolichs\perpatt';
Drc.beha = '\perpatt_behavioral';
Drc.post = '\PP_post_sca_';

[selfRatings, othrRatings] = deal(zeros(125,32));

for iPar = subNum
    part = [Drc.post, num2str(iPar)];
    dataPost = load([Drc.base, Drc.beha, part, part, '.mat'], 'd');
    dataPost = dataPost.d.data;

    selfSort = sortrows(dataPost{1,1},3);
    selfRatings(:,iPar) = selfSort(:,4);

    othrSort = sortrows(dataPost{1,2},3);
    othrRatings(:,iPar) = othrSort(:,4);
end

%% Check for NaNs in the data
if sum(isnan(selfRatings),'all') == 0 || sum(isnan(othrRatings),'all') == 0
    disp('No NaNs found');
else
    disp('NaNs found');
end

%% Reverse Code negative items to positive scores
load([Drc.base '\perpatt_analysis\RSA\modelRDMs\posneg_125'])
revScore = 8:-1:1;
revSelf = revScore(selfRatings(posneg_125==0,:));
revSelf = [selfRatings(1:40,:); revSelf; selfRatings(81:end,:)];

revOthr = revScore(othrRatings(posneg_125==0,:));
revOthr = [othrRatings(1:40,:); revOthr; othrRatings(81:end,:)];

%% Check correlations between self and other ratings
[selfCorr, othrCorr] = deal(zeros(size(subNum,2)));
for iRow = subNum
    for iCol = subNum
        selfCorr(iRow,iCol) = corr(revSelf(:,iRow),revSelf(:,iCol));
        othrCorr(iRow,iCol) = corr(revOthr(:,iRow),revOthr(:,iCol));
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

sgtitle({'PerPatt all 125 items' ,['Paired t-test t(' num2str(stats.df) ')= ' num2str(stats.tstat) ' , p = ' num2str(p)]})

%% Principal Component Analysis on the self-ratings
% Needs the format observations x variables
[coeff,~,~,~,explained] = pca(revSelf');
% Right now I only care about the % explained (use a Scree plot to visualise)
fh2 = figure; fh2.Position = [276,362,964,736]; subplot(2,2,1); hold on
bar(explained); plot(cumsum(explained)); ylim([0, 100]); 
ylabel('Variance Explained'); xlabel('Principal Components'); title('Self-Ratings')
subplot(2,2,2); imagesc(coeff'); colormap(viridis); xlabel('traits');
ylabel('Principal Components'); colorbar; title('Coefficients Self-Ratings')

[coeff,~,~,~,explained] = pca(revOthr');
subplot(2,2,3); hold on
bar(explained); plot(cumsum(explained)); ylim([0, 100]); 
ylabel('Variance Explained'); xlabel('Principal Components'); title('Other-Ratings')
subplot(2,2,4); imagesc(coeff'); colormap(viridis); xlabel('traits');
ylabel('Principal Components'); colorbar; title('Coefficients Other-Ratings')

sgtitle('PerPatt all 125 items')