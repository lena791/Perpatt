%% Rewrite of old analysis by Christoph
% original script: PP_firstlevel_1_1_1
clear 
fs       = filesep;
dir_base = 'C:\frolichs\perpatt\perpatt_analysis\standard';
sub      = 1:32;
conNames = {'s_con','s_ext','s_agr','s_neu','s_opn' ...
            'o_con','o_ext','o_agr','o_neu','o_opn' ...
            's-o_con','s-o_ext','s-o_agr','s-o_neu','s-o_opn' ...
            'o-s_con','o-s_ext','o-s_agr','o-s_neu','o-s_opn'};
% spm fmri

%% Run over participants
for n = sub
    subNum = print_runName('Participant', n);
    
    % Just get the single contrast of each self & other factor
    singleCon = [eye(10) zeros(10,6)];
    % Self minus Other and Other minus Self
    SelfOther = [eye(5) -eye(5) zeros(5,6)];
    OtherSelf = [-eye(5) eye(5) zeros(5,6)];

    conMat = repmat([singleCon; SelfOther; OtherSelf],1,5);
    
    jobs{1}.stats{1}.con.spmmat = {[dir_base fs 'big5\sub-' subNum '\SPM.mat']};
    for iCon = 1:length(conNames)
        jobs{1}.stats{1}.con.consess{iCon}.tcon.name    = conNames{iCon};
        jobs{1}.stats{1}.con.consess{iCon}.tcon.convec  = conMat(iCon,:);
        jobs{1}.stats{1}.con.consess{iCon}.tcon.sessrep = 'none';
    end
    jobs{1}.stats{1}.con.delete = 1;

    outputDir = [dir_base fs 'big5\sub-' subNum];
    cd(outputDir);

    % save and run job
    save contrasts.mat jobs
    spm_jobman('run','contrasts.mat');
    clear jobs
end % end subject
