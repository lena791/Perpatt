% Check the behavioral ratings of the participants
%% Settings
dir_beha = 'C:\frolichs\perpatt\perpatt_behavioral';
dir_post = '\PP_post_sca_';
dir_old  = 'C:\frolichs\perpatt\perpatt_analysis\old\behavioral';
dir_save = 'C:\frolichs\perpatt\perpatt_analysis\standard\figures';
load([dir_old, '\PP_adjectives_40.mat'], 'adjectives_80_to_40')
subs     = 1:32;
saveFig  = 0;
fs       = filesep;

%% Compare positive and negative ratings
fh1 = figure;
fh1.Position = [565,252,1294,846];

marg = [20, 80];
[allSelf, allOthr] = deal(zeros(40,32));
subIdx = [4:7,11:14,18:21,22:42];
bigIdx = [1:3,8:10,15:17];

for iSub = subs
    % load the data
    subStr   = num2str(iSub);
    part     = [dir_post, subStr];
    dataRate = load([dir_beha, part, part '.mat'], 'd');
    % Get the sorted self and other ratings
    self     = sortrows(dataRate.d.data{1,1},3);
    selfRate = self(logical(adjectives_80_to_40),4);
    othr     = sortrows(dataRate.d.data{1,2},3);
    othrRate = othr(logical(adjectives_80_to_40),4);
    allSelf(:,iSub) = selfRate; allOthr(:,iSub) = othrRate;
    % Plot for each participant in a subplot
    % Self
    subplot(6,7,subIdx(iSub)); hold on
    s1 = scatter(randi(marg,20,1)/100, selfRate(1:20));
    s2 = scatter((randi(marg,20,1)/100)+1, selfRate(21:40));
    % Other
    s3 = scatter(randi(marg,20,1)/100+2, othrRate(1:20));
    s4 = scatter((randi(marg,20,1)/100)+3, othrRate(21:40));
    % Plot Settings
    s1.CData = [0 .447 .741]; s2.CData = [0 .447 .741];
    s3.CData = [.85 .325 .098]; s4.CData = [.85 .325 .098];
    ylim([1, 9]); xticks(.5:1:3.5); xticklabels({'sP','sN','oP','oN'});
    ylabel('Rating'); title(['Participant ' subStr])
end

% Plot the average in a bigger plot
% Self
subplot(6,7,bigIdx); hold on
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
ylabel('Rating'); title('Average ratings of positive and negative items')
% sgtitle('Ratings of Positive and Negative items')

%% Consistency between yes' and no's
fh2 = figure;
fh2.Position = [565,252,1294,846];
[allSelfRate, allOthrRate] = deal(zeros(40,5,32));
% Indexes for subplots
subIdx = [4:7,11:14,18:21,25:28,32:35,39:84];
selfIdx = subIdx(1:2:end); othrIdx = subIdx(2:2:end);
bigSelf = [1:3,8:10,15:17];
bigOthr = [22:24,29:31,36:38];

% load the data, sort the items, add in matrix, plot
for iSub = subs
    subStr = num2str(iSub);
    for iSes = 1:5
        filename_sub = [dir_beha '\PP_data_sub_' subStr '_ses_' num2str(iSes) '\PP_data_sub_' subStr '_ses_' num2str(iSes)];
        load(filename_sub,'d');
        selfTrial = sortrows(d.data(d.data(:,5) == 1,:),4);
        allSelfRate(:,iSes,iSub) = selfTrial(:,7);
        othrTrial = sortrows(d.data(d.data(:,5) == 2,:),4);
        allOthrRate(:,iSes,iSub) = othrTrial(:,7);
    end
    subplot(12,7,selfIdx(iSub)); hold on
    histogram(sum(allSelfRate(:,:,iSub),2)); 
    ylim([0 20]); xlim([0 5]); xticks(0:5); title(['Participant ' subStr ' Self'])
    subplot(12,7,othrIdx(iSub)); hold on
    histogram(sum(allOthrRate(:,:,iSub),2),'Facecolor',[.85 .325 .098]);
    ylim([0 20]); xlim([0 5]); xticks(0:5); title('Other')
end
% Average consistency of items
subplot(12,7,bigSelf); hold on
histogram(mean(squeeze(sum(allSelfRate,2)),2))
title({'Average item consistency','Self'}); xlim([0 5]); ylim([0 20]); xticks(0:5);
subplot(12,7,bigOthr); hold on
histogram(mean(squeeze(sum(allOthrRate,2)),2),'Facecolor',[.85 .325 .098])
title('Other'); xlim([0 5]); ylim([0 20]); xticks(0:5);
sgtitle('Answer consistency over items (number of Yes'')')

%% Save Figures
if saveFig
    saveas(figure(fh1.Number), [dir_save fs 'beha_PosNegRate.png'])
    saveas(figure(fh2.Number), [dir_save fs 'beha_YesNoConsistency.png'])
end