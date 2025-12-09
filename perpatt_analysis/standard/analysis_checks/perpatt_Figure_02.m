% Get all the behavioral ratings so we can run a MLE on it

%% Settings
dir_beha = 'C:\frolichs\perpatt\perpatt_behavioral';
dir_post = '\PP_post_sca_';
dir_old  = 'C:\frolichs\perpatt\perpatt_analysis\old\behavioral';
subs     = 1:32;
fs       = filesep;
load([dir_old, '\PP_adjectives_40.mat'], 'adjectives_80_to_40')

%% Get data
% 'Wie schätzt du dich selbst ein?'
% 'Wie schätzt du die andere Person ein?'
% 'Wie positiv ist diese Eigenschaft?'
% 'Wie wichtig ist dir, ob du oder eine' 'andere Person diese Eigenschaft hat oder nicht?'
% 'Wie leicht fällt es dir,' 'dich selbst auf dieser Eigenschaft einzuschätzen?'
% 'Wie leicht fällt es dir, die andere Person auf dieser Eigenschaft einzuschätzen ?'
getRate     = zeros(40,6,32);
getRateFull = zeros(40*32,7);
revCode     = 8:-1:1;
parIdx      = 1:40:40*33;
self_other  = [];
self_other_full = [];

for iSub = subs
    % load the data
    subStr   = num2str(iSub);
    part     = [dir_post, subStr];
    dataRate = load([dir_beha, part, part '.mat'], 'd');

    % Sort and take the first 40 for the self- and other-ratings
    for iGetSO = 1:2
        soRate  = sortrows(dataRate.d.data{1,iGetSO},3);
        soRate  = soRate(logical(adjectives_80_to_40),4);
        rateRev = [soRate(1:20,1); revCode(soRate(21:40,1))'];
        getRate(:,iGetSO,iSub) = rateRev;
    end

    % Get the other types of ratings
    for iGet = 3:6
        getAll = sortrows(dataRate.d.data{1,iGet},3);
        getRate(:,iGet,iSub) = getAll(:,4);
    end

    getRateFull(parIdx(iSub):parIdx(iSub+1)-1,:) = [getRate(:,:,iSub) repelem(iSub,40,1)];
    % Rating, self = 0, other = 1, subject number
    self_other = [self_other; [[getRate(:,1,iSub); getRate(:,2,iSub)], ...
        [zeros(40,1); ones(40,1)], repelem(iSub,80,1)]]; %#ok<AGROW> 

    % 1) Rating, 2) self = 0, other = 1, 3) subject number, 4) how positive,
    % 5) how important, 6) how easy to rate (self & other)
    self_other_full = [self_other_full; [[getRate(:,1,iSub); getRate(:,2,iSub)], ...
        [zeros(40,1); ones(40,1)], repelem(iSub,80,1), repmat(getRate(:,3,iSub),2,1), ...
        repmat(getRate(:,4,iSub),2,1), [getRate(:,5,iSub);getRate(:,6,iSub)] ]]; %#ok<AGROW> 
end

%% Test ease of self-ratings
meanEase = [mean(squeeze(getRate(:,5,:)),1); mean(squeeze(getRate(:,6,:)),1)]';
% Paired Sample t-test
[~,p,~,stats] = ttest(meanEase(:,1),meanEase(:,2));
dispTStats(p,stats,meanEase)

%% Test and plot factor differences
meanSO = [mean(squeeze(getRate(:,1,:)),1); mean(squeeze(getRate(:,2,:)),1)]';
load('sortedItemFac.mat', 'sortedItemFac')
facNames = {'Neuroticism','Extraversion','Openness','Agreeableness','Conscientiousness'};
fac  = 5;
pVal = 0.05/fac; % Bonferroni Corrected
fh1 = figure; fh1.Position = [129,678,1111,420];
% participant, factor, self/ other
facAvg = zeros(32,5,2);
for iFac = 1:fac
    subplot(1,5,iFac)
    sortFac = sortedItemFac == iFac;
    facAvg(:,iFac,1) = mean(squeeze(getRate(sortFac,1,:)));
    facAvg(:,iFac,2) = mean(squeeze(getRate(sortFac,2,:)));
    [~,p,~,stats] = ttest(facAvg(:,iFac,1),facAvg(:,iFac,2));
    boxplot([facAvg(:,iFac,1),facAvg(:,iFac,2)])
    disp(' '); disp(facNames{iFac}); title(facNames{iFac})
    dispTStats(p,stats,[facAvg(:,iFac,1),facAvg(:,iFac,2)])
end

fh2 = figure; %fh2.Position = [];
boxplot(meanSO); title('Self and Other Ratings')

%% Put it all into one big figure
fhBig = figure; fhBig.Position = [414,678,826,420];
subplot(2,5,[1 2 6 7]); plotBoxScat(meanSO);
xticklabels({'Self','Other'}); title('Average Overall Ratings');
ylabel('Rating'); ylim([4 7.5]); text(-.1,7.55,'\fontsize{17}\bfa')

facCol = [.929 .694 .125; .494 .184 .556];
% Plot the Five Factor
subIdx = [3 4 5 8 9]; subLet = {'b','c','d','e','f'};
cnt = 1;
for iSub = subIdx
    subplot(2,5,iSub);
%     sortFac = sortedItemFac == cnt;
    plotBoxScat([facAvg(:,cnt,1),facAvg(:,cnt,2)],facCol)
    title(facNames{cnt}); ylim([4 7.5]); xticklabels({'Self','Other'});

    [~,p] = ttest(facAvg(:,cnt,1),facAvg(:,cnt,2));
    if p > 0.01
        text(1.2, 4.5, 'n.s.')
    elseif p <= (0.01/5)
        text(1.2, 4.5, '\fontsize{12}\bf**')
    else
        text(1.2, 4.5, '\fontsize{12}\bf*')
    end
    text(0,7.7,['\fontsize{17}\bf' subLet{cnt}])
    cnt = cnt + 1;
end

% Plot the ease of ratings
subplot(2,5,10); plotBoxScat([meanEase(:,1),meanEase(:,2)], ...
    [.466 .674 .188;.301 .745 .933]);
xticklabels({'Self','Other'}); title('Ease of Rating'); ylim([3.5 7.5])
[~,p] = ttest(meanEase(:,1),meanEase(:,2));
if p > 0.05
    text(1.2, 4, 'n.s.')
elseif p <= (0.05/5)
    text(1.2, 4, '\fontsize{12}\bf**')
else
    text(1.2, 4, '\fontsize{12}\bf*')
end
text(0,7.75,'\fontsize{17}\bfg')


%% Plot only the self and other-ratings and ease of rating
disp('Self vs Other ratings')
[~,p,~,stats] = ttest(meanSO(:,1),meanSO(:,2));
dispTStats(p,stats,meanSO)

% fhBig = figure; fhBig.Position = [414,678,826,420];
figure
subplot(1,2,1); plotBoxScat(meanSO);
xticklabels({'Self','Other'}); title('Average Overall Ratings');
ylabel('Rating'); ylim([min(meanSO,[],'all')*.9 8]);
text(-.1,8.15,'\fontsize{17}\bfa')


% Plot the ease of ratings
subplot(1,2,2); plotBoxScat([meanEase(:,1),meanEase(:,2)], ...
    [.466 .674 .188;.301 .745 .933]);
xticklabels({'Self','Other'}); title('Ease of Rating'); 
ylim([min(meanEase,[],'all')*.9 8])
[~,p,~,stats] = ttest(meanEase(:,1),meanEase(:,2));
dispTStats(p,stats,meanEase)
if p > 0.05
    text(1.2, 4, 'n.s.')
elseif p <= (0.05/5)
    text(1.2, 4, '\fontsize{12}\bf**')
else
    text(1.2, 4, '\fontsize{12}\bf*')
end
text(-.1,8.15,'\fontsize{17}\bfb')

% saveas(figure(1), 'C:\frolichs\perpatt\perpatt_analysis\standard\figures\figs_after_28.03.2023\behavioral_results.png')
% cropPlot('C:\frolichs\perpatt\perpatt_analysis\standard\figures\figs_after_28.03.2023\behavioral_results.png')

%% Save both variables

% writematrix(getRateFull,'C:\frolichs\perpatt\perpatt_analysis\standard\analysis_checks\getRateFull.csv')
% writematrix(getRate,'C:\frolichs\perpatt\perpatt_analysis\standard\analysis_checks\getRate.csv')
% writematrix(self_other,'C:\frolichs\perpatt\perpatt_analysis\standard\analysis_checks\self_other.csv')