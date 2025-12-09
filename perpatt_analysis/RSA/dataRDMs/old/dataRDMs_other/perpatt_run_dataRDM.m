% loop over the participants and calculate the data RDMs for specific ROIs
%% Settings
dir_base   = 'D:\New data\perpatt\perpatt_analysis\';
% Load the ROI mask
roi_base   = [dir_base 'perpatt_ROIs'];
% Change this to change the ROI
roi_choice = 'self-other_mPFC';
% roi_choice = 'monopoly_mPFC.mat';
dir_save   = [dir_base 'RSA\dataRDMs\dataRDM-' roi_choice];
load([roi_base '\' roi_choice])

% Participants
sub = 1:32;
dataRDM = cell(3,length(sub));

%% Run over all participants and get the data RDMs
for iSub = sub
    fprintf('Running Participant %02d...\n', iSub);
    dataRDM(:,iSub) = perpatt_calc_dataRDM(iSub, roiMask);
end

% save
save(dir_save,'dataRDM')
