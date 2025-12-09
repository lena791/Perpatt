%% Rewrite of old analysis by Christoph
% original script: pp_ana_job_1_1_1.m
% Control Analysis: uses a parametric modulator on the word length
% Expect visual cortex activity

%% Change according to your directory strucutre and scan parameters
fs       = filesep;
dir_base = 'C:\frolichs\perpatt\perpatt_analysis';
dir_ana  = '\standard\analysis_checks';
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
    
    outDir = [dir_base dir_ana '\word_length\sub-' subNum];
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
        f       = spm_select('List', dir_epi, '^swuaf.*\.nii'); 
        files   = cellstr([repmat([dir_epi fs],size(f,1),1) f]);
        
        matlabbatch{1}.spm.stats.fmri_spec.sess(k).scans = files;
        f = []; files = [];
        
        %% conditions
        filename_sub = [dir_beha '\PP_data_sub_' subStr '_ses_' num2str(k) '\PP_data_sub_' subStr '_ses_' num2str(k)];
        out = load(filename_sub);
        out.d.data(:,16) = out.d.data(:,3) - out.d.data(1,3) + 0.250;
        
        % When is the word presented (in seconds)
        wordPresent = out.d.data( out.d.data(:,4) ~= 0, 16);
        % What are the lengths of the presented words
        wordLength  = out.adjectives_40(out.d.data(out.d.data(:,4) ~= 0, 4));
        wordLength  = cellfun(@length, wordLength);

        matlabbatch{1}.spm.stats.fmri_spec.sess(k).cond.name     = 'Word_presentation';
        matlabbatch{1}.spm.stats.fmri_spec.sess(k).cond.onset    = wordPresent;
        matlabbatch{1}.spm.stats.fmri_spec.sess(k).cond.duration = 2.750;
        matlabbatch{1}.spm.stats.fmri_spec.sess(k).cond.tmod     = 0;
        matlabbatch{1}.spm.stats.fmri_spec.sess(k).cond.pmod(1).name  = 'Word_Length';
        matlabbatch{1}.spm.stats.fmri_spec.sess(k).cond.pmod(1).param = wordLength;
        matlabbatch{1}.spm.stats.fmri_spec.sess(k).cond.pmod(1).poly  = 1;

        length(out.adjectives_40{out.d.data(1,4)})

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
