% Script to run the monopoly_searchlight function using parallel processing
%% Settings
subjects = [1:4, 6:10, 12:25, 27:30];
dirData  = 'E:\frolichs\perpatt\other_code\HH_MonoRSA\DATA_1\stats_b_5_s_40_hh_m_2';
fs       = filesep;
% Self = 6:85, Other = 86:165
betaIdx  = 6:85;
betaNum  = 80;
slRadius = 5;

% These are just the regular 'online' ratings we have used before in PerLe
% load('C:\frolichs\perpatt\other_code\HH_MonoRSA\SCRIPTS_1_kassandra\MonoRSA_search_all_data_v1.mat', 'TRAIT_125_bot')
% trait_Reverse = TRAIT_125_bot;
% trait_Reverse(41:80,:) = 9 - trait_Reverse(41:80,:);
% selfRecodeRDM  = corr(trait_Reverse(1:80,:)','rows','pairwise');
% load('C:\frolichs\perpatt\other_code\HH_MonoRSA\DATA_1\rdmBig5mono.mat','rdmBig5mono')
load('E:\frolichs\perpatt\other_code\HH_MonoRSA\DATA_1\adjLen_differences.mat','adjLen_diff_abs')
modelRDM = adjLen_diff_abs;
% SL_#model name#_RDM_#betas used#Beta
niiName  = 'SL_wordLength_selfBeta';

%% Parallel Processing
try
    delete(workers);
catch
end
workers=parpool(9);

parfor iS = 1:length(subjects)
    iSub = subjects(iS);
    monopoly_searchlight(iSub,dirData,betaIdx,betaNum,slRadius,modelRDM,niiName)
end
delete(workers);

%% 2nd lvl contrast
spm_jobman('initcfg');

dir_base = [dirData '\searchlight'];
dir_2nd  = '2nd_lvl';
mkdir([dir_base fs dir_2nd]);

% Prepare folders and paths
con_dirs = [dir_base fs dir_2nd fs niiName]; %#ok<*SAGROW> 
mkdir(con_dirs);
cnt = 1;
for iSub = subjects
    subNum = print_runName('Participant', iSub);
    dir_sub = [dirData '\searchlight\sub-' subNum];
    con_scans.sub{cnt, 1} = [dir_sub fs niiName '_rad' num2str(slRadius) '.nii'];
    cnt = cnt + 1;
end

% original script start here% List of open inputs
jobs = {'C:\frolichs\perpatt\perpatt_analysis\standard\second_ck_v2_job.m'};
inputs = cell(2, 1);

inputs{1, 1} = cellstr(con_dirs); % Factorial design specification: Directory - cfg_files
inputs{2, 1} = cellstr(con_scans.sub); % Factorial design specification: Scans - cfg_files

spm('defaults', 'FMRI');
spm_jobman('run', jobs, inputs{:});
