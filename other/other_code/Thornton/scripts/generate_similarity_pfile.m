function generate_similarity_pfile(subs,pfile)
% generate_similarity.m
addpath(pwd)
disp(subs)
disp(pfile)
run(pfile)

%% settings
s.subs = subs; % vector of subjects to process
all_subs=[3:6 8:11 13:14 16:23 25:34 37:40 42:44];
s.targs = 1:s.targnum; % vector of targets
s.all = 1:(s.targnum*s.msnum); % vector of all conditions

s.savedir = s.crossdir;
s.inputdir = s.glmdir;
s.pfile = pfile; %[s.studydir s.mvpadir pfile];

%% auxiliarity function calls
% make sure we're starting in the correct directory
if ~strcmp(s.studydir,pwd)
    cd(s.studydir)
end

if ~exist(s.savedir)
    mkdir s.savedir
end

% make generic searchlight
s.gslight = mk_searchlight(s.searchsize);

%% read in cpm matrix (file of all 35 subjects' spurious correlations)
cpm_all = [s.studydir 'analysis/cpm_matrix.csv'];
% load file
cpm_all = dlmread(cpm_all);

%% main analysis loop
tic
sind=0;
for sn = all_subs
    % subject index
    sind = sind + 1; 
    % check if this subject is being run
    if any(sn==s.subs)
        disp(['Starting sub ' num2str(sn) ', index=' num2str(sind)])
        % subject number
        s.sn = sn;
        % get subject's cpm
        s.cpm = cpm_all(:,sind);
        % read in contrasts
        brain5D = make_brain5D(s);
        % make crossbrains
        [crossbrain_all, crossbrain_targ, crossbrain_ms] = crosscor(brain5D,s);
        % save crossbrains
        cd([s.studydir s.savedir])
        save(['s' num2dubstr(s.sn) '_' s.atype '_all.mat'],'crossbrain_all','-v7.3')
        save(['s' num2dubstr(s.sn) '_' s.atype '_targ.mat'],'crossbrain_targ','-v7.3')
        save(['s' num2dubstr(s.sn) '_' s.atype '_ms.mat'],'crossbrain_ms','-v7.3')
        fclose('all');
        cd(s.studydir)
        disp(['Done with subject ' num2str(sn) ' (' num2str(sind) '/' num2str(length(s.subs)) ')'])
        toc
    end
end
disp('finished generate similarity with pfile:')
disp(pfile)
disp('on subs: ')
disp(s.subs)

function brain5D = make_brain5D(s)
% makes a 5D brain: 
for targ = s.targs
    for ms = s.ms
        sstr = ['s' num2dubstr(s.sn)]; % assumes 's' as subject prefix
        fname = [s.studydir s.inputdir sstr filesep s.glmmaskdir 'con_0' num2tristr(((targ-1)*length(s.ms)+ms)*s.conmult + s.conoffset) '.nii'];
        [curvol,~] = spm_read_vols(spm_vol(fname));
        if targ == 1 && ms == 1
            brain5D = NaN([size(curvol) length(s.targs) length(s.ms)]);
        end
        brain5D(:,:,:,targ,ms) = curvol;        
    end
end
return

function [crossbrain_all, crossbrain_targ, crossbrain_ms] = crosscor(brain5D,s)
% cross-correlates conditions
    % cd([s.studydir s.inputdir 's' num2dubstr(s.sn)]);
    % disp(['running fix_spurious_correlations on subject s' num2dubstr(s.sn)])
    % cpm = fix_spurious_correlations_pfile(s.pfile);
    % disp('finished running fix_spurious_correlations')
    % cd(s.studydir)
    
    bsize = size(brain5D);
    bsize = bsize(1:3); % size of brain
    crossbrain_all = cell(bsize);
    crossbrain_targ = cell(bsize);
    crossbrain_ms = cell(bsize);
    targcomb = repmat(1:3,[1,25]);
    mscomb = lapply_stretch(1:25,3);
    for x = 1:bsize(1);
        disp(['slice ' num2str(x) '/' num2str(bsize(1))])
        for y = 1:bsize(2);
            for z = 1:bsize(3);
                center = [x y z];
                slen = size(s.gslight,1);
                slight = s.gslight + repmat(center,[slen 1]);
                if (min(min(slight)) <= 0) || sum(max(slight)>bsize) > 0
                    crossbrain_all{x,y,z} = NaN;
                    crossbrain_targ{x,y,z} = NaN;
                    crossbrain_ms{x,y,z} = NaN;
                else
                    allt = NaN(max(s.all),slen);
                    for vox = 1:slen
                        tvals = brain5D(slight(vox,1),slight(vox,2),slight(vox,3),:,:);
                        tvals = tvals(:);
                        if sum(tvals) ~= 0
                            allt(:,vox) = tvals;
                        end
                    end
                    sel = sum(isnan(allt))>0;
                    allt(:,sel) = [];
                    if size(allt,2) < 30
                        crossbrain_all{x,y,z} = NaN;
                        crossbrain_targ{x,y,z} = NaN;
                        crossbrain_ms{x,y,z} = NaN;
                    else
                        targt = NaN(length(s.targs),size(allt,2));
                        mst = NaN(length(s.ms),size(allt,2));
                        for targ = s.targs
                            targt(targ,:) = mean(allt(targcomb==targ,:));
                        end
                        for ms = s.ms
                            mst(ms,:) = mean(allt(mscomb==ms,:));
                        end

                        dissmatrix = pdist(allt,'correlation');
                        %Each time a 75x75 pattern dissimilarity matrix is calculated
                        % regress out the cpm before proceeding:
                        [~,~,resid] = regress(dissmatrix',[ones(2775,1) s.cpm]);

                        crossbrain_all{x,y,z} = resid;
                        crossbrain_targ{x,y,z} = pdist(targt,'correlation');                        
                        crossbrain_ms{x,y,z} = pdist(mst,'correlation');
                    end
                end
            end
        end
    end

return
