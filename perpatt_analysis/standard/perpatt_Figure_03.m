% Get contrast values from ROI
% ### For the Big 5 ###
%% Settings
dir_Big5 = 'C:\frolichs\perpatt\perpatt_analysis\standard\big5\';
fol_Big5 = 'big5\';
tname_b5 = [13,11,12,14,15];
fol_name = {'Agreeableness','Conscientiousness','Extraversion','Neuroticism','Openness'};

dir_ROI  = 'C:\frolichs\perpatt\perpatt_analysis\perpatt_ROIs\';
name_ROI = 'self-other_mPFC.mat';
subs     = 32;
stats_B5 = zeros(subs,5);

%% Load info
load([dir_ROI name_ROI]);

for iFol = 1:length(tname_b5)
    conNum = strValwZeros(tname_b5(iFol),4);
    for iSub = 1:subs
        subNum = print_runName('Participant',iSub);
        fol_nii = [dir_Big5 fol_Big5 'sub-' subNum '\spmT_' conNum '.nii'];
        % Load the contrast volume
        con_vol = spm_read_vols(spm_vol(fol_nii));
        % Extract the voxels from the mask
        con_mask = con_vol(roiMask);
        % Calculate the stats (Mean and SEM)
        stats_B5(iSub,iFol) = mean(con_mask);
    end
end

%% Plot the results
fh1 = figure; fh1.Position = [680,701,670,397];
plotBoxScat(stats_B5)
ylabel({'Parameter estimates (a.u.)','Self > Other ratings'}); xticks(1:5);
xticklabels(fol_name);

%% ### For the Interaction ###
% Want to create bar plots for the four conditions: SP SN OP ON
dir_rate = 'C:\frolichs\perpatt\perpatt_analysis\standard\analysis_checks\idv_ratings\';
tPos     = 4:7;
name_ROI = 'interaction_one_mPFC.mat';
load([dir_ROI name_ROI]);
stats_Int = zeros(subs,4);

for iFol = 1:length(tPos)
    conNum = strValwZeros(tPos(iFol),4);
    for iSub = 1:subs
        subNum = print_runName('Participant',iSub);
        fol_nii = [dir_rate 'sub-' subNum '\spmT_' conNum '.nii'];
        % Load the contrast volume
        con_vol = spm_read_vols(spm_vol(fol_nii));
        % Extract the voxels from the mask
        con_mask = con_vol(roiMask);
        % Calculate the stats (Mean and SEM)
        stats_Int(iSub,iFol) = mean(con_mask);
    end
end

%% Plot the results
fol_name = {'Self Pos','Self Neg','Other Pos', 'Other Neg'};
fh2 = figure; fh2.Position = [680,701,670,397];
plotBoxScat(stats_Int)
ylabel({'Parameter estimates (a.u.)','Individual Contrasts'}); xticks(1:5);
xticklabels(fol_name);
