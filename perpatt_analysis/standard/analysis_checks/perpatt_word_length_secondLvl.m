%% Rewrite of old analysis by Christoph
% original script: PP_second_1_1_1
clear
spm_jobman('initcfg');
spm fmri

conName = 'word_length';

%% Settings
fs = filesep;
dir_base = 'C:\frolichs\perpatt\perpatt_analysis\standard\analysis_checks';
dir_2nd  = '2nd_lvl';
sub      = 1:32; 
% mkdir([dir_base fs dir_2nd]);

con_dir = [dir_base fs dir_2nd fs conName]; %#ok<*SAGROW> 
mkdir(con_dir);
for iSub = sub
    subNum = print_runName('Participant', iSub);
    dir_sub = [dir_base '\word_length\sub-' subNum];
    con_scans.sub{iSub, 1} = [dir_sub fs 'con_0001.nii'];
end

%% original script start here% List of open inputs
jobfile = 'C:\frolichs\perpatt\perpatt_analysis\standard\second_ck_v2_job.m';
jobs = repmat(jobfile, 1, 1);
inputs = cell(2, 1);

inputs{1, 1} = cellstr(con_dir); % Factorial design specification: Directory - cfg_files
inputs{2, 1} = cellstr(con_scans.sub); % Factorial design specification: Scans - cfg_files

spm('defaults', 'FMRI');
spm_jobman('run', jobs, inputs{:});
