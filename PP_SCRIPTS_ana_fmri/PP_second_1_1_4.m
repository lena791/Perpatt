%% EP fMRI data on kassandra
% by christoph.w.korn@gmail.com
clear


%% folders & variables
spm_jobman('initcfg');
spm fmri
fs          = filesep;
local_kas   = 2;
if local_kas == 1
    % dir_base    = 'C:\HAMBURG\CM_fMRI_data'; 
elseif local_kas == 2
    dir_base    = '/projects/crunchie/korn/PerPatt_kas';
end


%% Change according to your directory strucutre and scan parameters
dir_analysis_base   = 'PP_ANA';
dir_fMRI_base       = 'PP_FMRI_USE';
dir_script          = 'PP_SCRIPTS_ana_fmri';

number_of_analysis_behaviour    = '1';
number_of_analysis_scanner      = '1';
number_of_analysis_model        = '4';

dir_analysis_scanner    = ['PP_ana_' number_of_analysis_behaviour '_s_' number_of_analysis_scanner '_m_' number_of_analysis_model];
dir_second_level        = ['2nd_level_b_' number_of_analysis_behaviour '_s_' number_of_analysis_scanner '_m_' number_of_analysis_model '_1to32'];
    
sub         = 1:32; 
cond_num    = 4;

% contrast names
T.contrasts = {};
for i_con = 1:cond_num
    T.contrasts = [T.contrasts, {['c_' num2str(i_con)]}];
end
T.contrasts = [T.contrasts, {'s_m_o'}];
T.contrasts = [T.contrasts, {'o_m_s'}];
T.contrasts = [T.contrasts, {'left_m_right'}];
T.contrasts = [T.contrasts, {'right_m_left'}];
T.contrasts = [T.contrasts, {'inter_1'}];
T.contrasts = [T.contrasts, {'inter_2'}];
    
contrastNames   = T.contrasts;
    
conImages       = {};
for i_con = 1:size(contrastNames,2);    
    if i_con < 10
        conImages = [conImages, {['con_000' num2str(i_con) '.nii,1']}];
    elseif i_con < 100
        conImages = [conImages, {['con_00'  num2str(i_con) '.nii,1']}];
    end
end

    
for i_con = 1:length(contrastNames)
    
    con_dirs{i_con} = [dir_base fs dir_analysis_base fs dir_analysis_scanner fs dir_second_level fs contrastNames{i_con}];
    mkdir(con_dirs{i_con});
    
    for i_sub = 1:length(sub)
        
        dir_sub = ['PP_b_' number_of_analysis_behaviour '_s_' number_of_analysis_scanner '_m_' number_of_analysis_model '_s_' num2str( sub( i_sub ) )];
        dir_sub_total = [dir_base fs dir_analysis_base fs dir_analysis_scanner fs dir_sub];
        
        con_scans{ i_con }.sub{ i_sub, 1 } = [dir_base fs dir_analysis_base fs dir_analysis_scanner fs dir_sub fs conImages{ i_con }];
         
    end
end


%% original script start here% List of open inputs
% Factorial design specification: Directory - cfg_files
% Factorial design specification: Scans - cfg_files
nrun = length(contrastNames); % enter the number of runs here
jobfile = {[ dir_base fs dir_script fs 'second_ck_v2_job.m']};
jobs = repmat(jobfile, 1, nrun);
inputs = cell(2, nrun);
for crun = 1:nrun
    inputs{1, crun} = cellstr( con_dirs{ crun }); % Factorial design specification: Directory - cfg_files
    inputs{2, crun} = cellstr( con_scans{ crun }.sub ); % Factorial design specification: Scans - cfg_files
end
spm('defaults', 'FMRI');
spm_jobman('run', jobs, inputs{:});
