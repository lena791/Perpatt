%% perpatt_getItemBetas
% Gets the beta's for each of the items (split for self- and other-ratings)

%% Change according to your directory strucutre and scan parameters
fs       = filesep;
dir_base = 'C:\frolichs\perpatt\perpatt_analysis';
dir_ana  = '\RSA';

% This data is on: DNHI_Drive4
dir_fMRI = 'G:\Perpatt_Preprocessed';
dir_beha = 'C:\frolichs\perpatt\perpatt_behavioral';

%% subjects
sub      = 1:32;
estimate = 1;
ortho_yn = 0;
blockNo  = 5; % i.e. sessions
spm fmri

for n = sub
    subNum = print_runName('Participant', n);
    subStr = num2str(n);
    
    outDir = [dir_base dir_ana '\itemBetaUnsmooth\sub-' subNum];
    mkdir(outDir)
    matlabbatch{1}.spm.stats.fmri_spec.dir            = {outDir};
    matlabbatch{1}.spm.stats.fmri_spec.timing.units   = 'secs';
    matlabbatch{1}.spm.stats.fmri_spec.timing.RT      = 1.313; 
    matlabbatch{1}.spm.stats.fmri_spec.timing.fmri_t  = 42;
    matlabbatch{1}.spm.stats.fmri_spec.timing.fmri_t0 = 21;
    
    for k = 1:blockNo
        
        %% scans
        runNum  = print_runName('Run', k);
        dir_run = ['sub-' subNum '_run-' runNum];

        dir_epi = [dir_fMRI fs 'sub-' subNum fs 'func' fs dir_run];
        % Take smoothed or unsmoothed
        f       = spm_select('List', dir_epi, '^wuaf.*\.nii'); 
        files   = cellstr([repmat([dir_epi fs],size(f,1),1) f]);
        
        matlabbatch{1}.spm.stats.fmri_spec.sess(k).scans = files;
        f = []; files = [];
        
        %% conditions
        filename_sub = [dir_beha '\PP_data_sub_' subStr '_ses_' num2str(k) '\PP_data_sub_' subStr '_ses_' num2str(k)];
        out = load(filename_sub);
        out.d.data(:,16) = out.d.data(:,3) - out.d.data(1,3) + 0.250;
        
        for i_cdi = 1:40
            matlabbatch{1}.spm.stats.fmri_spec.sess(k).cond(i_cdi).name     = ['s_' num2str(i_cdi)];
            matlabbatch{1}.spm.stats.fmri_spec.sess(k).cond(i_cdi).onset    = ...
                out.d.data( out.d.data(:,5)==1 & out.d.data(:,4)==i_cdi, 16);
            matlabbatch{1}.spm.stats.fmri_spec.sess(k).cond(i_cdi).duration = 2.750;
            matlabbatch{1}.spm.stats.fmri_spec.sess(k).cond(i_cdi).tmod     = 0;
        end
        
        for i_cdi = 41:80
            matlabbatch{1}.spm.stats.fmri_spec.sess(k).cond(i_cdi).name     = ['o_' num2str(i_cdi)];
            matlabbatch{1}.spm.stats.fmri_spec.sess(k).cond(i_cdi).onset    = ...
                out.d.data( out.d.data(:,5)==2 & out.d.data(:,4)==i_cdi-40, 16);
            matlabbatch{1}.spm.stats.fmri_spec.sess(k).cond(i_cdi).duration = 2.750;
            matlabbatch{1}.spm.stats.fmri_spec.sess(k).cond(i_cdi).tmod     = 0;
        end
        
        matlabbatch{1}.spm.stats.fmri_spec.sess(k).multi   = {''};
        matlabbatch{1}.spm.stats.fmri_spec.sess(k).regress = struct('name', {}, 'val', {});
        
        %% motion, heart, breathing
        motion_file     = spm_select('List', dir_epi, '^.*\.txt$');
        multiregFile    = sprintf('regs%d_%d.mat',n,k);
        R               = textread([dir_epi fs motion_file]); %#ok<DTXTRD> 
        multiregPath    = [outDir fs multiregFile];
        save(multiregPath, 'R');
        matlabbatch{1}.spm.stats.fmri_spec.sess(k).multi_reg = {multiregPath};
        R = [];
        
        %% hpf
        matlabbatch{1}.spm.stats.fmri_spec.sess(k).hpf = 128;
        
    end % block number

    matlabbatch{1}.spm.stats.fmri_spec.fact = struct('name', {}, 'levels', {});
    matlabbatch{1}.spm.stats.fmri_spec.bases.hrf.derivs = [0 0];
    matlabbatch{1}.spm.stats.fmri_spec.volt = 1;
    matlabbatch{1}.spm.stats.fmri_spec.global = 'None';
    matlabbatch{1}.spm.stats.fmri_spec.mthresh = 0.8;
    matlabbatch{1}.spm.stats.fmri_spec.mask = {''};
    matlabbatch{1}.spm.stats.fmri_spec.cvi = 'AR(1)';
    
    %% run batch
    cfg_util('initjob', matlabbatch);
    cfg_util('run', matlabbatch);
    cfg_util('deljob', matlabbatch);
    
    if estimate
        clear matlabbatch
        outputDir_SPM = [outDir fs 'SPM.mat'];

        matlabbatch{1}.spm.stats.fmri_est.spmmat = {outputDir_SPM};
        matlabbatch{1}.spm.stats.fmri_est.write_residuals = 0;
        matlabbatch{1}.spm.stats.fmri_est.method.Classical = 1;
    end
    
    %% run batch
    cfg_util('initjob', matlabbatch);
    cfg_util('run', matlabbatch);
    cfg_util('deljob', matlabbatch);
    
    clear matlabbatch
    
end % subject
