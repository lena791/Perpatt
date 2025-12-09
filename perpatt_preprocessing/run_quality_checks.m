%% Runs the quality checks for each participant
% Will run parallel through the whole pipeline for each participant

%% General settings preprocessing
spm_jobman('initcfg');
spm fmri
version = '1.0';

fs = filesep;
% Change these paths still to point towards the HDD
dir_full   = 'G:\Perpatt_Preprocessed';
dir_save   = 'C:\frolichs\perpatt\quality_checks\';
dir_spm    = fileparts(which('spm'));
dir_spm_T1 = fullfile(dir_spm,'canonical','avg152T1.nii');

%% Run over all participants
for iPar = 1:32
    subNum = print_runName('Start Analysis', iPar);
    dir_par   = [dir_full fs 'sub-' subNum fs 'func'];

    %% Quality checks
    quality_realignment(dir_par, [dir_save 'motion'], subNum, fs)
    
    quality_coregistration(dir_par, [dir_save 'coregistration'], dir_spm_T1, fs, subNum)
end
