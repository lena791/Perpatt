% Need to run perpatt_check_beh_ratings first
fh3 = figure;
fh3.Position = [322,340,1127,714];
hold on
%% Reverse code the negative item
revCode = 8:-1:1;
allSelfrev = [allSelf(1:20,:); revCode(allSelf(21:40,:))];
allOthrrev = [allOthr(1:20,:); revCode(allOthr(21:40,:))];

%% This does not work with regular plotting, so use Raincloud plots instead
[cb] = cbrewer2('qual', 'Set3', 12, 'pchip');

subplot(3,5,1:5)
raincloud_plot(allSelfrev(:),'box_on',1,'color',cb(1,:),'box_dodge', 1, 'box_dodge_amount',0.15)
title('Self-Ratings'); xlim([0 9]); %xlabel('ratings');
text(4,-.2,['M = ' num2str(mean(allSelfrev(:))), ', SD = ' num2str(std(allSelfrev(:)))])

subplot(3,5,6:10)
raincloud_plot(allOthrrev(:),'box_on',1,'color',cb(2,:),'box_dodge', 1, 'box_dodge_amount',0.15)
title('Other-Ratings'); xlim([0 9]); %xlabel('ratings')
text(4,-.2,['M = ' num2str(mean(allOthrrev(:))), ', SD = ' num2str(std(allOthrrev(:)))])

[~,p,~,stats] = ttest2(allSelfrev(:),allOthrrev(:));
text(2,.4,['Two-sample t-test: t(' num2str(stats.df) ') = ' num2str(stats.tstat) ', p = ' num2str(round(p,5))])

%%
% Statistics between positive
% [~,p] = ttest2(mean(allSelf(1:20,:),2),mean(allOthr(1:20,:),2));
% plot([.5 2.5],[.8 .8],'k'); text(1.05,1,['p = ' num2str(p)]);
% 
% [~,p] = ttest2(mean(allSelf(21:40,:),2),mean(allOthr(21:40,:),2));
% plot([1.5 3.5],[.5 .5],'k'); text(2.5,.7,['p = ' num2str(p)]);

% Plot Settings
% s1.CData = [0 .447 .741]; s2.CData = [0 .447 .741];
% s3.CData = [.85 .325 .098]; s4.CData = [.85 .325 .098];
% ylim([0, 8]); xticks(.5:1:3.5); xticklabels({'Self Positive','Self Negative','Other Positive','Other Negative'});
% xtickangle(15)
% ylabel('Rating'); title('Average ratings of positive and negative items')
% 
% subplot(2,2,2)
% hold on
% histogram(mean(squeeze(sum(allSelfRate,2)),2))
% title({'Average item consistency','Self'}); xlim([0 5]); ylim([0 20]); xticks(0:5);
% 
% subplot(2,2,4)
%  hold on
% histogram(mean(squeeze(sum(allOthrRate,2)),2),'Facecolor',[.85 .325 .098])
% title('Other'); xlim([0 5]); ylim([0 20]); xticks(0:5);
% sgtitle('Answers during fMRI task')

%% Split-up for the Big-5
load('C:\frolichs\perpatt\perpatt_analysis\standard\sortedItemFac.mat')
% fh4 = figure; fh4.Position = [322,440,1008,614];
facNames = {'Neuroticism','Extraversion','Openness','Agreeableness','Conscientiousness'};
facSep = cell(5,2);

for iFac = 1:5
    itemSort = sortedItemFac == iFac;
    itmSelf = allSelfrev(itemSort,:);
    facSep{iFac,1} = itmSelf(:);

    itmOthr = allOthrrev(itemSort,:);
    facSep{iFac,2} = itmOthr(:);
    facLen = length(facSep{iFac,1});
    
    % Plotting of results
    subplot(3,5,10+iFac); hold on

    boxplot([itmSelf(:), itmOthr(:)]); title(facNames{iFac})
    scatter((randi([30,70],facLen*2,1)/100) + repelem([0;1],facLen,1),[itmSelf(:); itmOthr(:)])
    xticklabels({'Self','Other'}); ylabel('Rating')
    [~,p,~,stats] = ttest2(itmSelf(:),itmOthr(:),'tail','right');

    yPos = -2.4; if mod(iFac,2) == 0; yPos = -3.2; end
    text(-.5,yPos,['ttest2: t(' num2str(stats.df) ') = ' num2str(round(stats.tstat,4)) ', p = ' num2str(round(p,4))])
    text(.3, -1.4,['\mu:' num2str(round(mean(itmSelf(:)),4))])
    text(1.6,-1.4,['\mu:' num2str(round(mean(itmOthr(:)),4))])
end
% sgtitle('Comparing individual factor ratings')
