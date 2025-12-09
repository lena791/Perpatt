%% copy and rename relevant MLRSA contrasts for searchlight in reproducible way
% by christoph.w.korn@gmail.com 2018
clear all


%% folders & variables
version         = '1_1';
fs              = filesep;
dir_base        = 'G:\HH_ZURICH_1\HH_MONOPOLY_RSA'; 
dir_from_1      = 'ANALSYS_1';
dir_toto_1      = 'MonoRSA_TOOL_1/MASK_1';
dir_part_model  = 'stats_b_5_s_40_hh_m_2'; % combined as single name
dir_base_script = 'C:\HAMBURG\HH_MonoRSA_TOOL_1\SCRIPTS_1';
% combine
dir_from_2      = [ dir_base fs dir_from_1 fs dir_part_model ];
dir_toto_2      = [ dir_base fs dir_toto_1 fs dir_part_model ];
% mask 2nd level
dir_mask        = [ dir_from_2 fs '2nd_level' fs 'cb_1' fs 'mask.nii' ];


%% Subjects
sub_vec        = [1:4,6:10,12:25,27:30];

for i_sub = 1:length(sub_vec)
    
    sub_use     = sub_vec(i_sub);
   
    source      = dir_mask;
    destin      = [ dir_toto_2 fs 's' num2str(sub_use) '_mask.nii' ]; % 
    
    [status(i_sub,1),msg{i_sub,1}] = copyfile(source,destin);
end

%% save
cd( dir_base_script )
save( ['copy_mask_' version] )