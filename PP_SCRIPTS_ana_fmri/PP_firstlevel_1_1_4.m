% function MLRSA_firstlevel_1_1_1
%%% Changed from: firstlevel_cm_ana_loca_2_v2_online_kas
% repmat([eye(6), zeros(6)]1,6)
clear 


%% Change according to your directory strucutre and scan parameters
fs                  = filesep;
dir_base            = '/projects/crunchie/korn/PerPatt_kas'; 
dir_analysis_base   = 'PP_ANA';
dir_fMRI_base       = 'PP_FMRI_USE';


number_of_analysis_behaviour    = '1';
number_of_analysis_scanner      = '1';
number_of_analysis_model        = '4';

dir_analysis_scanner            = ['PP_ana_' number_of_analysis_behaviour '_s_' number_of_analysis_scanner '_m_' number_of_analysis_model];

sub         = 1:32;
cond_num    = 4;
blockNo     = 5;

spm fmri

for n = 1:length(sub)
            
    sub_string = num2str(sub(n));
    dir_analysis_scanner_sub    = ['PP_b_' number_of_analysis_behaviour '_s_' number_of_analysis_scanner '_m_' number_of_analysis_model '_s_' sub_string];
  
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
    
    con_build_1 = [eye(cond_num), zeros(cond_num,6)];
    con_build_2 = [+1,+1,-1,-1, zeros(1,6);
                   -1,-1,+1,+1, zeros(1,6);
                   +1,-1,+1,-1, zeros(1,6);
                   -1,+1,-1,+1, zeros(1,6);
                   +1,-1,-1,+1, zeros(1,6);
                   -1,+1,+1,-1, zeros(1,6);];
                   
    con_build   = [con_build_1; con_build_2];
    T.contrastVectors = repmat(con_build,1,blockNo);
    
    k = 1;
    jobs{1}.stats{1}.con.spmmat    = {[dir_base fs dir_analysis_base fs dir_analysis_scanner fs dir_analysis_scanner_sub fs 'SPM.mat']};
     
    % Specify tcontrasts
    for cont_nr = 1:length(T.contrasts)
        contrasttype    = T.contrasts{cont_nr};
        contr_input     = T.contrastVectors(cont_nr,:);

        % setup job structure for contrasts
        jobs{1}.stats{1}.con.consess{k}.tcon.name           = contrasttype;
        jobs{1}.stats{1}.con.consess{k}.tcon.convec         = contr_input;
        jobs{1}.stats{1}.con.consess{k}.tcon.sessrep        = 'none';
        k = k+1;
    end

    
    % very important little setting. IF 1 THEN ALL EXISTING CONTRASTS ARE
    % DELETED
    jobs{1}.stats{1}.con.delete                         = 1;

    % outputDir = [dir_base fs name_subj{n} fs dir_stats];
    outputDir = [dir_base fs dir_analysis_base fs dir_analysis_scanner fs dir_analysis_scanner_sub];
    cd (outputDir);
    % save and run job
    save contrasts.mat jobs
    disp(['RUNNING contrast specification for subject number  ' sub_string]);
    spm_jobman('run','contrasts.mat');
    disp(['Contasts created for ' num2str(n) ' subjects']);
    clear jobs

end   % end of subject loop