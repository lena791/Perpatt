% Run the 2nd lvl contrast for the searchlight files

spm_jobman('initcfg');
% spm fmri

conNames = {'s_con','s_ext','s_agr','s_neu','s_opn' ...
            'o_con','o_ext','o_agr','o_neu','o_opn' ...
            's-o_con','s-o_ext','s-o_agr','s-o_neu','s-o_opn' ...
            'o-s_con','o-s_ext','o-s_agr','o-s_neu','o-s_opn'};

%% Settings
fs = filesep;
dir_base = 'C:\frolichs\perpatt\perpatt_analysis\standard';
dir_2nd  = 'big5_2nd_lvl';
sub      = 1:32; 
mkdir([dir_base fs dir_2nd]);

for iCon = 1:length(conNames)
    con_dirs{iCon} = [dir_base fs dir_2nd fs conNames{iCon}]; %#ok<*SAGROW> 
    mkdir(con_dirs{iCon});
    for iSub = sub
        subNum = print_runName('Participant', iSub);
        dir_sub = [dir_base '\big5\sub-' subNum];
        con_scans{iCon}.sub{iSub, 1} = [dir_sub fs 'con_' strValwZeros(iCon,4) '.nii'];
    end
end

%% original script start here% List of open inputs
nrun = length(conNames); % enter the number of runs here
jobfile = {[dir_base fs 'second_ck_v2_job.m']};
jobs = repmat(jobfile, 1, nrun);
inputs = cell(2, nrun);
for crun = 1:nrun
    inputs{1, crun} = cellstr(con_dirs{crun}); % Factorial design specification: Directory - cfg_files
    inputs{2, crun} = cellstr(con_scans{crun}.sub); % Factorial design specification: Scans - cfg_files
end
spm('defaults', 'FMRI');
spm_jobman('run', jobs, inputs{:});