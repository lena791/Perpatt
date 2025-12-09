fh3 = figure;

subplot(2,2,[1,3]);
hold on
s1 = scatter(randi(marg,20,1)/100, mean(allSelf(1:20,:),2));
s2 = scatter((randi(marg,20,1)/100)+1, mean(allSelf(21:40,:),2));
% Statistics within self
[~,p] = ttest2(mean(allSelf(1:20,:),2),mean(allSelf(21:40,:),2));
plot([.5 1.5],[1.2 1.2],'k'); text(.55,1.4,['p = ' num2str(p)]);

% Other
s3 = scatter(randi(marg,20,1)/100+2, mean(allOthr(1:20,:),2));
s4 = scatter((randi(marg,20,1)/100)+3, mean(allOthr(21:40,:),2));
% Statistics within other
[~,p] = ttest2(mean(allOthr(1:20,:),2),mean(allOthr(21:40,:),2));
plot([2.5 3.5],[1.2 1.2],'k'); text(2.55,1.4,['p = ' num2str(p)]);

% Statistics between positive
[~,p] = ttest2(mean(allSelf(1:20,:),2),mean(allOthr(1:20,:),2));
plot([.5 2.5],[.8 .8],'k'); text(1.05,1,['p = ' num2str(p)]);

[~,p] = ttest2(mean(allSelf(21:40,:),2),mean(allOthr(21:40,:),2));
plot([1.5 3.5],[.5 .5],'k'); text(2.5,.7,['p = ' num2str(p)]);

% Plot Settings
s1.CData = [0 .447 .741]; s2.CData = [0 .447 .741];
s3.CData = [.85 .325 .098]; s4.CData = [.85 .325 .098];
ylim([0, 8]); xticks(.5:1:3.5); xticklabels({'Self Positive','Self Negative','Other Positive','Other Negative'});
xtickangle(15)
ylabel('Rating'); title('Average ratings of positive and negative items')

subplot(2,2,2)
hold on
histogram(mean(squeeze(sum(allSelfRate,2)),2))
title({'Average item consistency','Self'}); xlim([0 5]); ylim([0 20]); xticks(0:5);

subplot(2,2,4)
 hold on
histogram(mean(squeeze(sum(allOthrRate,2)),2),'Facecolor',[.85 .325 .098])
title('Other'); xlim([0 5]); ylim([0 20]); xticks(0:5);
sgtitle('Answers during fMRI task')