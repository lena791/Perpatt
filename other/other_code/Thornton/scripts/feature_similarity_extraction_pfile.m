function feature_similarity_extraction_pfile(pfile)
	% feature_similarity_extraction.m
	addpath(pwd)
	disp('feature_similarity_extraction_pfile')
	s.subs = [3:6 8:11 13:14 16:23 25:34 37:40 42:44]; % vector of subjects to process (all)
	disp(s.subs)
	s.pfile = pfile;
	disp(pfile)
	run(pfile)

	s.targs = 1:s.targnum; % vector of targets
	s.inputdir = s.glmdir; % random effects directory
	s.savedir = s.anovadir;

	%% read in cpm matrix (file of all 35 subjects' spurious correlations)
    cpm_all = [s.studydir 'analysis/cpm_matrix.csv'];
    % load file
    cpm_all = dlmread(cpm_all);

	%% read in and transform mask
    s.Vout = spm_vol([s.studydir s.refvol]); % YOUR REFERENCE IMAGE HERE
    vi = spm_vol([s.studydir 'analysis' filesep 'ms1_featuremask.img']);
    v = spm_read_vols(vi);
    vout = s.Vout;
    if length(vout)>1
        vout = vout(1);
    end
    T = vout.mat;
    outmap = NaN(vout.dim);
    [x y z] = ind2sub(size(v),find(~isnan(v)));
    xyz_vox = [x y z]';
    xyz_vox = [xyz_vox;ones(1,length(x))];
    xyz_mni = vi.mat*xyz_vox;
    xyz = xyz_mni(1:3,:)';
    coordinate = [xyz ones(length(x),1)]*(inv(T))';
    coordinate(:,4) = [];
    coordinate = round(coordinate);
    negcor = sum(coordinate < 1,2)==0;
    coordinate = coordinate(negcor,:);
    x = x(negcor);
    y = y(negcor);
    z = z(negcor);
    hicor = coordinate(:,1) > 79 | coordinate(:,2) > 95 | coordinate(:,3) > 69;
    coordinate = coordinate(~hicor,:);
    x = x(~hicor);
    y = y(~hicor);
    z = z(~hicor);
    for i = 1:size(coordinate,1)
        outmap(coordinate(i,1),coordinate(i,2),coordinate(i,3))=v(x(i),y(i),z(i));
    end
    pmask.img = outmap>0;
    s.mask = pmask.img;
    

	%% auxiliarity function calls
	% make sure we're starting in the correct directory
	if ~strcmp(s.studydir,pwd)
	    cd(s.studydir)
	end

	%% main analysis loop
	% preallocate matrices
	allmat = NaN(length(s.targs)*length(s.ms)*(length(s.targs)*length(s.ms)-1)/2,length(s.subs));
	targmat = NaN(length(s.targs)*(length(s.targs)-1)/2,length(s.subs));
	msmat = NaN(length(s.ms)*(length(s.ms)-1)/2,length(s.subs));

	tic
	sind = 0;
	for sn = s.subs
	    sind = sind + 1;
	    s.sn = sn;
	    s.cpm = cpm_all(:,sind);
	    brain5D = make_brain5D(s);
	    [allmat(:,sind), targmat(:,sind), msmat(:,sind)] = make_cors(brain5D,s);
	    disp(['Done with subject ' num2str(sn) ' (' num2str(sind) '/' num2str(length(s.subs)) ')'])
	    toc
	end
	csvwrite([s.savedir 'gcormat_' s.atype '_all.csv'], allmat);
	csvwrite([s.savedir 'gcormat_' s.atype '_targ.csv'], targmat);
	csvwrite([s.savedir 'gcormat_' s.atype '_ms.csv'], msmat);
return

function brain5D = make_brain5D(s)
	% makes a 5D brain: 
	for targ = s.targs
	    for ms = s.ms
	        sstr = ['s' num2dubstr(s.sn)]; % assumes 's' as subject prefix
	        fname = [s.studydir s.inputdir sstr filesep s.glmmaskdir 'con_0' num2tristr(((targ-1)*s.msnum+ms)*s.conmult+s.conoffset) '.nii'];
	        [curvol,~] = spm_read_vols(spm_vol(fname));
	        if targ == 1 && ms == 1
	            brain5D = NaN([size(curvol) length(s.targs) length(s.ms)]);
	        end
	        brain5D(:,:,:,targ,ms) = curvol;        
	    end
	end
return

function [allcors, targcors, mscors] = make_cors(brain5D, s)
    % cd([s.studydir s.inputdir 's' num2dubstr(s.sn)]);
    % disp(['running fix_spurious_correlations on subject s' num2dubstr(s.sn)])
    % cpm = fix_spurious_correlations_pfile(s.pfile);
    % disp('finished running fix_spurious_correlations')
    % cd(s.studydir)
    
	featbrainall = NaN(length(s.targs)*length(s.ms), sum(s.mask(:)));
	featbraintarg = NaN(length(s.targs), sum(s.mask(:)));
	featbrainms = NaN(length(s.ms), sum(s.mask(:)));
	targcomb = repmat(1:3,[1,25]);
	mscomb = lapply_stretch(1:25,3);
	for targ = s.targs
	    for ms = s.ms
	        curcond = brain5D(:,:,:,targ,ms);
	        featcond = curcond(s.mask);
	        featbrainall(targ+(ms-1)*length(s.targs),:) = featcond;
	    end
	end
	for targ = s.targs
	    featbraintarg(targ,:) = mean(featbrainall(targcomb==targ,:));
	end
	for ms = s.ms
	    featbrainms(ms,:) = mean(featbrainall(mscomb==ms,:));
	end

	xNaN = isnan(sum(featbraintarg));
	fa = featbrainall;
	ft = featbraintarg;
	fm = featbrainms;
	featbrainall = NaN(length(s.targs)*length(s.ms), (sum(s.mask(:)))-sum(xNaN));
	featbraintarg = NaN(length(s.targs), (sum(s.mask(:)))-sum(xNaN));
	featbrainms = NaN(length(s.ms), (sum(s.mask(:)))-sum(xNaN));

	i=0;
	for j = 1:length(xNaN)
	    if xNaN(j) == 0
	        i = i+1;
	        featbrainall(:,i) = fa(:,j);
	        featbraintarg(:,i) = ft(:,j);
	        featbrainms(:,i) = fm(:,j);
	    end
	end

	dissmatrix = pdist(featbrainall,'correlation')';
	%Each time a 75x75 pattern dissimilarity matrix is calculated
	% regress out the cpm before proceeding:
	[~,~,resid] = regress(dissmatrix,[ones(2775,1) s.cpm]);
	allcors = resid;
	targcors = pdist(featbraintarg,'correlation')';
	mscors = pdist(featbrainms,'correlation')';
return


function stretched = lapply_stretch(x,n)
    stretched = NaN(length(x)*n,1);
    for i = x
        stretched(((i-1)*n + 1):(i*n)) = i;
    end
return
