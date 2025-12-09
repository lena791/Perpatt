%% Rewrite of old analysis by Christoph
% original script: PP_firstlevel_1_1_1
clear 
fs       = filesep;
dir_base = 'C:\frolichs\perpatt\perpatt_analysis\standard';
sub         = 1:32;
cond_num    = 4;
blockNo     = 5;

spm fmri

%% Run over participants
for n = sub
    subNum = print_runName('Participant', n);

    % contrast names
    T.contrasts = {};
    for i_con = 1:cond_num
        T.contrasts = [T.contrasts, {['c_' num2str(i_con)]}];
    end
    T.contrasts = [T.contrasts, {'s_m_o'}];
    T.contrasts = [T.contrasts, {'o_m_s'}]; 
    T.contrasts = [T.contrasts, {'p_m_n'}]; 
    T.contrasts = [T.contrasts, {'n_m_p'}]; 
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
    jobs{1}.stats{1}.con.spmmat = {[dir_base fs 'regular_univariate_plusRT\sub-' subNum '\SPM.mat']};
    
    % Specify tcontrasts
    for cont_nr = 1:length(T.contrasts)
        contrasttype = T.contrasts{cont_nr};
        contr_input  = T.contrastVectors(cont_nr,:);

        % setup job structure for contrasts
        jobs{1}.stats{1}.con.consess{k}.tcon.name    = contrasttype;
        jobs{1}.stats{1}.con.consess{k}.tcon.convec  = contr_input;
        jobs{1}.stats{1}.con.consess{k}.tcon.sessrep = 'none';
        k = k+1;
    end

    jobs{1}.stats{1}.con.delete = 1;

    outputDir = [dir_base fs 'regular_univariate_plusRT\sub-' subNum];
    cd(outputDir);

    % save and run job
    save contrasts.mat jobs
    spm_jobman('run','contrasts.mat');
    clear jobs
end % end subject
