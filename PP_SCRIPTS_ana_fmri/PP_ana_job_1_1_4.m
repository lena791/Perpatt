%% new getonsets
% adapted from cm_ana_job_2_loca_v4_online_kas_spike_online
clear all
cwd = pwd;


%% Change according to your directory strucutre and scan parameters
fs                  = filesep;
dir_base            = '/projects/crunchie/korn/PerPatt_kas'; 
dir_analysis_base   = 'PP_ANA';
dir_fMRI_base       = 'PP_FMRI_USE';


number_of_analysis_behaviour    = '1';
number_of_analysis_scanner      = '1';
number_of_analysis_model        = '4';

ses_string_vec = {'ses_1','ses_2','ses_3','ses_4','ses_5'};
dir_analysis_behviour           = 'PP_BEH_DATA';
dir_analysis_scanner            = ['PP_ana_' number_of_analysis_behaviour '_s_' number_of_analysis_scanner '_m_' number_of_analysis_model];

mkdir(dir_analysis_scanner);


%% subjects
sub      = 1:32;
estimate = 1;
ortho_yn = 0;
blockNo  = 5; % i.e. sessions

%% spm
spm fmri


for n = 1:length(sub)
    
    sub_string = num2str(sub(n));   
        
    cd([dir_base fs dir_analysis_base]);    
    cd(dir_analysis_scanner);
    dir_analysis_scanner_sub            = ['PP_b_' number_of_analysis_behaviour '_s_' number_of_analysis_scanner '_m_' number_of_analysis_model '_s_' sub_string];
    mkdir(dir_analysis_scanner_sub);
    
    outputDir = [dir_base fs dir_analysis_base fs dir_analysis_scanner fs dir_analysis_scanner_sub];
    
    %-----------------------------------------------------------------------
    % Job saved on 11-Mar-2016 11:20:25 by cfg_util (rev $Rev: 6134 $)
    % spm SPM - SPM12 (6225)
    % cfg_basicio BasicIO - Unknown
    %-----------------------------------------------------------------------
    matlabbatch{1}.spm.stats.fmri_spec.dir              = {outputDir}; % '<UNDEFINED>';
    matlabbatch{1}.spm.stats.fmri_spec.timing.units     = 'secs'; % 'scans';
    matlabbatch{1}.spm.stats.fmri_spec.timing.RT        = 1.313; 
    matlabbatch{1}.spm.stats.fmri_spec.timing.fmri_t    = 42;
    matlabbatch{1}.spm.stats.fmri_spec.timing.fmri_t0   = 21;
    
    for k = 1:blockNo
        
        %% scans
        dir_fMRI_sub        = ['PP_sub_' num2str(sub(n))];
        dir_sess_specified  = [ses_string_vec{k}];
        epiDir              = [dir_base fs dir_fMRI_base fs dir_fMRI_sub fs dir_sess_specified];        
        f                   = spm_select('List', epiDir, '^swuf.*\.nii'); % Select UNsmoothed normalised images
        files               = cellstr([repmat([epiDir fs],size(f,1),1) f]);
        
        matlabbatch{1}.spm.stats.fmri_spec.sess(k).scans                    = files; % '<UNDEFINED>';
        
        f = []; files = [];
        
        %% conditions
        cd([dir_base fs dir_analysis_behviour]);
        filename_sub = ['PP_data_sub_' sub_string '_ses_' num2str(k)];
        cd( filename_sub )
        clear out
        out = load(filename_sub);
        out.d.data(:,16) = out.d.data(:,3) - out.d.data(1,3) + 0.250; % plus t_prefix
        
        % delete not answered trials 
        out.d.data( isnan(out.d.data(:,10)), :) = [];
        
        %for i_cdi = 1:6 
        i_cdi = 1;    
        matlabbatch{1}.spm.stats.fmri_spec.sess(k).cond(i_cdi).name             = 'sleft'; % ['cdi_' num2str(i_cdi)];
        matlabbatch{1}.spm.stats.fmri_spec.sess(k).cond(i_cdi).onset            = out.d.data( out.d.data(:,5)==1 & out.d.data(:,10)==1, 16); % '<UNDEFINED>';
        matlabbatch{1}.spm.stats.fmri_spec.sess(k).cond(i_cdi).duration         = 2.750;
        matlabbatch{1}.spm.stats.fmri_spec.sess(k).cond(i_cdi).tmod             = 0;
        
        i_cdi = 2;    
        matlabbatch{1}.spm.stats.fmri_spec.sess(k).cond(i_cdi).name             = 'sright'; % ['cdi_' num2str(i_cdi)];
        matlabbatch{1}.spm.stats.fmri_spec.sess(k).cond(i_cdi).onset            = out.d.data( out.d.data(:,5)==1 & out.d.data(:,10)==2, 16); % '<UNDEFINED>';
        matlabbatch{1}.spm.stats.fmri_spec.sess(k).cond(i_cdi).duration         = 2.750;
        matlabbatch{1}.spm.stats.fmri_spec.sess(k).cond(i_cdi).tmod             = 0;
        
        i_cdi = 3;    
        matlabbatch{1}.spm.stats.fmri_spec.sess(k).cond(i_cdi).name             = 'oleft'; % ['cdi_' num2str(i_cdi)];
        matlabbatch{1}.spm.stats.fmri_spec.sess(k).cond(i_cdi).onset            = out.d.data( out.d.data(:,5)==2 & out.d.data(:,10)==1, 16); % '<UNDEFINED>';
        matlabbatch{1}.spm.stats.fmri_spec.sess(k).cond(i_cdi).duration         = 2.750;
        matlabbatch{1}.spm.stats.fmri_spec.sess(k).cond(i_cdi).tmod             = 0;
        
        i_cdi = 4;    
        matlabbatch{1}.spm.stats.fmri_spec.sess(k).cond(i_cdi).name             = 'oright'; % ['cdi_' num2str(i_cdi)];
        matlabbatch{1}.spm.stats.fmri_spec.sess(k).cond(i_cdi).onset            = out.d.data( out.d.data(:,5)==2 & out.d.data(:,10)==2, 16); % '<UNDEFINED>';
        matlabbatch{1}.spm.stats.fmri_spec.sess(k).cond(i_cdi).duration         = 2.750;
        matlabbatch{1}.spm.stats.fmri_spec.sess(k).cond(i_cdi).tmod             = 0;
        %end        
        
        matlabbatch{1}.spm.stats.fmri_spec.sess(k).multi                    = {''};
        matlabbatch{1}.spm.stats.fmri_spec.sess(k).regress                  = struct('name', {}, 'val', {});
        
        
        %% motion, heart, breathing
        motion_file     = spm_select('List', epiDir, '^.*\.txt$');
        multiregFile    = sprintf('regs%d_%d.mat',sub(n),k);
        R               = textread([epiDir fs motion_file]);       
        multiregPath    = [outputDir fs multiregFile];
        save(multiregPath, 'R');
        matlabbatch{1}.spm.stats.fmri_spec.sess(k).multi_reg                = {multiregPath}; % {''}; %
        R_read = []; R = [];
        
        
        %% hpf
        matlabbatch{1}.spm.stats.fmri_spec.sess(k).hpf                      = 128;
        
        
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
        outputDir_SPM = [outputDir fs 'SPM.mat'];
        %-----------------------------------------------------------------------
        % Job saved on 11-Mar-2016 12:14:08 by cfg_util (rev $Rev: 6134 $)
        % spm SPM - SPM12 (6225)
        % cfg_basicio BasicIO - Unknown
        %-----------------------------------------------------------------------
        matlabbatch{1}.spm.stats.fmri_est.spmmat = {outputDir_SPM}; % '<UNDEFINED>';
        matlabbatch{1}.spm.stats.fmri_est.write_residuals = 0;
        matlabbatch{1}.spm.stats.fmri_est.method.Classical = 1;
    end
    
    
    %% run batch
    cfg_util('initjob', matlabbatch);
    cfg_util('run', matlabbatch);
    cfg_util('deljob', matlabbatch);
    
    clear matlabbatch
    
end % subject

