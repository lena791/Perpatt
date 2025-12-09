%% Rewrite of old analysis by Christoph
% original script: PP_second_1_1_1
clear
spm_jobman('initcfg');
spm fmri

%% Settings
fs = filesep;
dir_base = 'C:\frolichs\perpatt\perpatt_analysis\standard\regular_univariate_plusRT';
dir_2nd  = '2nd_lvl';
sub      = 1:32; 
cond_num = 4;
mkdir([dir_base fs dir_2nd]);

% contrast names
T.contrasts = {};
for iCon = 1:cond_num
    T.contrasts = [T.contrasts, {['c_' num2str(iCon)]}];
end
T.contrasts   = [T.contrasts, {'s_m_o'}];
T.contrasts   = [T.contrasts, {'o_m_s'}];
T.contrasts   = [T.contrasts, {'p_m_n'}];
T.contrasts   = [T.contrasts, {'n_m_p'}];
T.contrasts   = [T.contrasts, {'inter_1'}];
T.contrasts   = [T.contrasts, {'inter_2'}];
contrastNames = T.contrasts;
    
conImages = {};
for iCon = 1:size(contrastNames,2)
    if iCon < 10
        conImages = [conImages, {['con_000' num2str(iCon) '.nii,1']}]; %#ok<*AGROW> 
    elseif iCon < 100
        conImages = [conImages, {['con_00'  num2str(iCon) '.nii,1']}];
    end
end

for iCon = 1:length(contrastNames)
    con_dirs{iCon} = [dir_base fs dir_2nd fs contrastNames{iCon}]; %#ok<*SAGROW> 
    mkdir(con_dirs{iCon});
    for iSub = sub
        subNum = print_runName('Participant', iSub);
        dir_sub = [dir_base '\sub-' subNum];
        con_scans{iCon}.sub{iSub, 1} = [dir_sub fs conImages{iCon}];
    end
end

%% original script start here% List of open inputs
nrun = length(contrastNames); % enter the number of runs here
jobfile = {'C:\frolichs\perpatt\perpatt_analysis\standard\second_ck_v2_job.m'};
jobs = repmat(jobfile, 1, nrun);
inputs = cell(2, nrun);
for crun = 1:nrun
    inputs{1, crun} = cellstr(con_dirs{crun}); % Factorial design specification: Directory - cfg_files
    inputs{2, crun} = cellstr(con_scans{crun}.sub); % Factorial design specification: Scans - cfg_files
end
spm('defaults', 'FMRI');
spm_jobman('run', jobs, inputs{:});
