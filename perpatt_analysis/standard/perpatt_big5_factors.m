%% Rewrite of old analysis by Christoph
% original script: pp_ana_job_1_1_1.m

%% Change according to your directory strucutre and scan parameters
fs       = filesep;
dir_base = 'C:\frolichs\perpatt\perpatt_analysis';
dir_ana  = '\standard';
dir_fMRI = 'F:\PerPatt_clean';
dir_beha = 'C:\frolichs\perpatt\perpatt_behavioral';
load([dir_base dir_ana '\big5_items.mat'])

%% subjects
sub      = 1:32;
estimate = 1;
ortho_yn = 0;
blockNo  = 5; % i.e. sessions
% spm fmri

for n = sub
    subNum = print_runName('Participant', n);
    subStr = num2str(n);
    
    outDir = [dir_base dir_ana '\big5\sub-' subNum];
    mkdir(outDir)
    matlabbatch{1}.spm.stats.fmri_spec.dir              = {outDir};
    matlabbatch{1}.spm.stats.fmri_spec.timing.units     = 'secs';
    matlabbatch{1}.spm.stats.fmri_spec.timing.RT        = 1.313; 
    matlabbatch{1}.spm.stats.fmri_spec.timing.fmri_t    = 42;
    matlabbatch{1}.spm.stats.fmri_spec.timing.fmri_t0   = 21;
    
    for k = 1:blockNo
        
        %% scans
        runNum  = print_runName('Run', k);
        dir_run = ['sub-' subNum '_run-' runNum];

        dir_epi = [dir_fMRI fs 'sub-' subNum fs dir_run];
        f       = spm_select('List', dir_epi, '^swuaf.*\.nii'); 
        files   = cellstr([repmat([dir_epi fs],size(f,1),1) f]);
        
        matlabbatch{1}.spm.stats.fmri_spec.sess(k).scans = files;
        f = []; files = [];
        
        %% conditions
        filename_sub = [dir_beha '\PP_data_sub_' subStr '_ses_' num2str(k) '\PP_data_sub_' subStr '_ses_' num2str(k)];
        out = load(filename_sub);
        out.d.data(:,16) = out.d.data(:,3) - out.d.data(1,3) + 0.250;
        
        selfData = out.d.data( out.d.data(:,5)==1,:);
        othrData = out.d.data( out.d.data(:,5)==2,:);

        i_cdi = 1;
        matlabbatch{1}.spm.stats.fmri_spec.sess(k).cond(i_cdi).name     = 'Self_Conscientious';
        matlabbatch{1}.spm.stats.fmri_spec.sess(k).cond(i_cdi).onset    = getItemsFromIndex(selfData, items.con);
        matlabbatch{1}.spm.stats.fmri_spec.sess(k).cond(i_cdi).duration = 2.750;
        matlabbatch{1}.spm.stats.fmri_spec.sess(k).cond(i_cdi).tmod     = 0;
        
        i_cdi = 2;
        matlabbatch{1}.spm.stats.fmri_spec.sess(k).cond(i_cdi).name     = 'Self_Extraversion';
        matlabbatch{1}.spm.stats.fmri_spec.sess(k).cond(i_cdi).onset    = getItemsFromIndex(selfData, items.ext);
        matlabbatch{1}.spm.stats.fmri_spec.sess(k).cond(i_cdi).duration = 2.750;
        matlabbatch{1}.spm.stats.fmri_spec.sess(k).cond(i_cdi).tmod     = 0;
        
        i_cdi = 3;
        matlabbatch{1}.spm.stats.fmri_spec.sess(k).cond(i_cdi).name     = 'Self_Agreeableness';
        matlabbatch{1}.spm.stats.fmri_spec.sess(k).cond(i_cdi).onset    = getItemsFromIndex(selfData, items.agr);
        matlabbatch{1}.spm.stats.fmri_spec.sess(k).cond(i_cdi).duration = 2.750;
        matlabbatch{1}.spm.stats.fmri_spec.sess(k).cond(i_cdi).tmod     = 0;
        
        i_cdi = 4;
        matlabbatch{1}.spm.stats.fmri_spec.sess(k).cond(i_cdi).name     = 'Self_Neuroticism';
        matlabbatch{1}.spm.stats.fmri_spec.sess(k).cond(i_cdi).onset    = getItemsFromIndex(selfData, items.neu);
        matlabbatch{1}.spm.stats.fmri_spec.sess(k).cond(i_cdi).duration = 2.750;
        matlabbatch{1}.spm.stats.fmri_spec.sess(k).cond(i_cdi).tmod     = 0;

        i_cdi = 5;
        matlabbatch{1}.spm.stats.fmri_spec.sess(k).cond(i_cdi).name     = 'Self_Openness';
        matlabbatch{1}.spm.stats.fmri_spec.sess(k).cond(i_cdi).onset    = getItemsFromIndex(selfData, items.opn);
        matlabbatch{1}.spm.stats.fmri_spec.sess(k).cond(i_cdi).duration = 2.750;
        matlabbatch{1}.spm.stats.fmri_spec.sess(k).cond(i_cdi).tmod     = 0;

        i_cdi = 6;
        matlabbatch{1}.spm.stats.fmri_spec.sess(k).cond(i_cdi).name     = 'Othr_Conscientious';
        matlabbatch{1}.spm.stats.fmri_spec.sess(k).cond(i_cdi).onset    = getItemsFromIndex(othrData, items.con);
        matlabbatch{1}.spm.stats.fmri_spec.sess(k).cond(i_cdi).duration = 2.750;
        matlabbatch{1}.spm.stats.fmri_spec.sess(k).cond(i_cdi).tmod     = 0;
        
        i_cdi = 7;
        matlabbatch{1}.spm.stats.fmri_spec.sess(k).cond(i_cdi).name     = 'Othr_Extraversion';
        matlabbatch{1}.spm.stats.fmri_spec.sess(k).cond(i_cdi).onset    = getItemsFromIndex(othrData, items.ext);
        matlabbatch{1}.spm.stats.fmri_spec.sess(k).cond(i_cdi).duration = 2.750;
        matlabbatch{1}.spm.stats.fmri_spec.sess(k).cond(i_cdi).tmod     = 0;
        
        i_cdi = 8;
        matlabbatch{1}.spm.stats.fmri_spec.sess(k).cond(i_cdi).name     = 'Othr_Agreeableness';
        matlabbatch{1}.spm.stats.fmri_spec.sess(k).cond(i_cdi).onset    = getItemsFromIndex(othrData, items.agr);
        matlabbatch{1}.spm.stats.fmri_spec.sess(k).cond(i_cdi).duration = 2.750;
        matlabbatch{1}.spm.stats.fmri_spec.sess(k).cond(i_cdi).tmod     = 0;
        
        i_cdi = 9;
        matlabbatch{1}.spm.stats.fmri_spec.sess(k).cond(i_cdi).name     = 'Othr_Neuroticism';
        matlabbatch{1}.spm.stats.fmri_spec.sess(k).cond(i_cdi).onset    = getItemsFromIndex(othrData, items.neu);
        matlabbatch{1}.spm.stats.fmri_spec.sess(k).cond(i_cdi).duration = 2.750;
        matlabbatch{1}.spm.stats.fmri_spec.sess(k).cond(i_cdi).tmod     = 0;

        i_cdi = 10;
        matlabbatch{1}.spm.stats.fmri_spec.sess(k).cond(i_cdi).name     = 'Othr_Openness';
        matlabbatch{1}.spm.stats.fmri_spec.sess(k).cond(i_cdi).onset    = getItemsFromIndex(othrData, items.opn);
        matlabbatch{1}.spm.stats.fmri_spec.sess(k).cond(i_cdi).duration = 2.750;
        matlabbatch{1}.spm.stats.fmri_spec.sess(k).cond(i_cdi).tmod     = 0;
        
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


%% 
function itm = getItemsFromIndex(allItems,Indices)
    itm = zeros(1,length(Indices));
    cnt = 1;
    for iInd = Indices'
        itm(cnt) = allItems(allItems(:,4) == iInd,16);
        cnt = cnt + 1;
    end
end