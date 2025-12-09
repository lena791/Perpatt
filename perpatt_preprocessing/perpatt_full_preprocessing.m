%% General settings preprocessing
spm_jobman('initcfg');
spm fmri
version  = '1.0';

fs       = filesep;
dir_full = 'G:\perpatt\perpatt_bids';
dir_save = 'G:\perpatt\quality_checks\';

%% Loop over the participants (in Parallel)
% Start the parallel pool with 5 workers (so 5 are left over for Christoph)

try
    delete(workers)
catch
end
workers = parpool(10);

%% Actual preprocessing pipeline
parfor iPar = 1:32
    % Select all the functional files
    subNum = print_runName('Start Analysis', iPar);
    dir_par   = [dir_full fs 'sub-' subNum fs 'func'];

    dir_files = dir([dir_par fs 'sub-*']);
    files  = cell(1, length(dir_files));
    for iCheck = 1:size(dir_files,1)
        dir_ses = [dir_par fs dir_files(iCheck).name];
        files_spm_select = spm_select('List', dir_ses, '^fPRISMA.*\.nii$');
        files{1, iCheck}  = cellstr([repmat([dir_ses fs],size(files_spm_select,1),1) files_spm_select]);
    end

    % Select the VDM files
    dir_fmap   = [dir_full fs 'sub-' subNum fs 'fmap'];
    dir_phase  = dir([dir_fmap fs 'fmap-02' fs 'sPRISMA*']);
    fmap_phase = [dir_phase.folder fs dir_phase.name];

    dir_magn   = dir([dir_fmap fs 'fmap-01' fs 'sPRISMA*01.nii']);
    fmap_magn  = [dir_magn.folder fs dir_magn.name];
    
    % Select the Anatomical
    dir_anat   = [dir_full fs 'sub-' subNum fs 'anat'];
    dir_anat   = dir([dir_anat fs 'sPRISMA*01.nii']);
    anat       = [dir_anat.folder fs dir_anat.name];

    jobs = {'C:\frolichs\perpatt\perpatt_preprocessing\perpatt_full_preprocessing_job.m'};
    inputs = cell(8, 1);

    inputs{1, 1} = files{1,1};
    inputs{2, 1} = files{1,2};
    inputs{3, 1} = files{1,3};
    inputs{4, 1} = files{1,4};
    inputs{5, 1} = files{1,5};
    inputs{6, 1} = {fmap_phase};
    inputs{7, 1} = {fmap_magn};
    inputs{8, 1} = {anat};

    spm('defaults', 'FMRI');
    spm_jobman('run', jobs, inputs{:});

    % Move the files from the harddrive to another drive
    src = [dir_full fs 'sub-' subNum];
    des = 'G:\Perpatt_Preprocessed';
    movefile(src,des)
end