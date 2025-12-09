%% Rewrite of old analysis by Christoph
% original script: PP_firstlevel_1_1_1
clear 
fs       = filesep;
dir_base = 'C:\frolichs\perpatt\perpatt_analysis\standard\analysis_checks';
sub      = 1:32;
% spm fmri

% There's only the single contast we care about
conVec = [repmat([0 1 zeros(1,6)],1,5) zeros(1,5)];

%% Run over participants
for n = sub
    subNum = print_runName('Participant', n);
    
    jobs{1}.stats{1}.con.spmmat = {[dir_base fs 'word_length\sub-' subNum '\SPM.mat']};
    jobs{1}.stats{1}.con.consess{1}.tcon.name    = 'Word_Length';
    jobs{1}.stats{1}.con.consess{1}.tcon.convec  = conVec;
    jobs{1}.stats{1}.con.consess{1}.tcon.sessrep = 'none';
    jobs{1}.stats{1}.con.delete = 1;

    outputDir = [dir_base fs 'word_length\sub-' subNum];
    cd(outputDir);

    % save and run job
    save contrasts.mat jobs
    spm_jobman('run','contrasts.mat');
    clear jobs
end % end subject
