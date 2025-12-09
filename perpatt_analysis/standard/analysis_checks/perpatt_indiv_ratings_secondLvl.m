%% Rewrite of old analysis by Christoph
% original script: PP_second_1_1_1
clear
spm_jobman('initcfg');
% spm fmri

%% Settings
% conNames = {'idv_self','idv_other','idv_s-o','idv_o-s'};
% conNames = {'self-other','pos-neg','interact'};
conNames = {'self-other','pos-neg','interact','selfpos','selfneg','othrpos','othrneg'};
fs = filesep;
dir_base = 'C:\frolichs\perpatt\perpatt_analysis\standard\analysis_checks';
% dir_2nd  = '2nd_lvl';
sub      = 1:32; 
% mkdir([dir_base fs dir_2nd]);

%%
for iCon = 1:length(conNames)
    con_dirs{iCon} = [dir_base fs 'idv_ratings_23.03.2023' fs conNames{iCon}]; %#ok<*SAGROW>
    mkdir(con_dirs{iCon});
    for iSub = sub
        subNum = print_runName('Participant', iSub);
        dir_sub = [dir_base '\idv_ratings\sub-' subNum];
        con_scans{iCon}.sub{iSub, 1} = [dir_sub fs 'con_' strValwZeros(iCon,4) '.nii'];
    end
end

%% original script start here% List of open inputs
nrun = length(conNames); % enter the number of runs here
jobfile = {'C:\frolichs\perpatt\perpatt_analysis\standard\second_ck_v2_job.m'};
jobs = repmat(jobfile, 1, nrun);
inputs = cell(2, nrun);
for crun = 1:nrun
    inputs{1, crun} = cellstr(con_dirs{crun}); % Factorial design specification: Directory - cfg_files
    inputs{2, crun} = cellstr(con_scans{crun}.sub); % Factorial design specification: Scans - cfg_files
end
spm('defaults', 'FMRI');
spm_jobman('run', jobs, inputs{:});
