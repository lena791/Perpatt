%% Rewrite of old analysis by Christoph
% original script: PP_second_1_1_1
clear
spm_jobman('initcfg');
% spm fmri

%% Same settings as the perpatt_run_searchlight script
subjects = 1:32;
dirData  = 'G:\New data\perpatt\perpatt_analysis\RSA\itemBetaUnsmooth';
slRadius = 5;
niiName  = 'SL_wordlengthAbsRDM_rad5';
fs = filesep;
dir_base = 'G:\New data\perpatt\perpatt_analysis\RSA\Searchlight';
dir_2nd  = '2nd_lvl';
mkdir([dir_base fs dir_2nd]);

%% Prepare folders and paths
con_dirs = [dir_base fs dir_2nd fs niiName]; %#ok<*SAGROW> 
mkdir(con_dirs);
for iSub = subjects
    subNum = sprintf('%02d', iSub);

    dir_sub = [dirData '\sub-' subNum];
    con_scans.sub{iSub, 1} = [dir_sub fs niiName '_rad' num2str(slRadius) '.nii'];
end

%% original script start here% List of open inputs
% nrun = length(conNames); % enter the number of runs here
jobs = {'G:\New data\perpatt\perpatt_analysis\standard\second_ck_v2_job.m'};
inputs = cell(2, 1);

inputs{1, 1} = cellstr(con_dirs); % Factorial design specification: Directory - cfg_files
inputs{2, 1} = cellstr(con_scans.sub); % Factorial design specification: Scans - cfg_files

spm('defaults', 'FMRI');
spm_jobman('run', jobs, inputs{:});
