%% copy and rename relevant MLRSA contrasts for searchlight in reproducible way
% by christoph.w.korn@gmail.com 2018
clear all


%% folders & variables
version         = '1_1';
fs              = filesep;
dir_base        = 'G:\HH_ZURICH_1\HH_MONOPOLY_RSA';  
dir_from_1      = 'ANALSYS_1';
dir_toto_1      = 'MonoRSA_TOOL_1/DATA_1';
dir_part_model  = 'stats_b_5_s_40_hh_m_2'; % combined as single name
dir_base_script = 'C:\HAMBURG\HH_MonoRSA_TOOL_1\SCRIPTS_1';
% combine
dir_from_2      = [ dir_base fs dir_from_1 fs dir_part_model ];
dir_toto_2      = [ dir_base fs dir_toto_1 fs dir_part_model ];


%% which contrasts
con_vec = {};
for i_vec = 6:165
    if i_vec < 10
        con_vec = [con_vec, ['spmT_000', num2str(i_vec)]];
    elseif i_vec < 100
        con_vec = [con_vec, ['spmT_00', num2str(i_vec)]];
    elseif i_vec < 1000
        con_vec = [con_vec, ['spmT_0', num2str(i_vec)]];
    end
end


%% Subjects
sub_vec        = [1:4,6:10,12:25,27:30];

for i_sub = 1:length(sub_vec)
    
    sub_use     = sub_vec(i_sub);
    dir_from_s  = [ dir_from_2 fs dir_part_model '_sub_' num2str(sub_use) ];
        
    for i_con = 1:length(con_vec)        

        source = [ dir_from_s fs con_vec{i_con} '.nii' ]; % 'C:\HAMBURG\CM_fMRI_data\TOOL_1\DATA_1\s1_spmT_0010.nii';
        destin = [ dir_toto_2 fs 's' num2str(sub_use) '_' con_vec{i_con} '.nii' ]; %'C:\HAMBURG\CM_fMRI_data\TOOL_1\DATA_1_test\s01_spmT_0010.nii';

        [status(i_sub,i_con),msg{i_sub,i_con}] = copyfile(source,destin);
    
    end
end

%% save
cd( dir_base_script )
save( ['copy_search_' version] )