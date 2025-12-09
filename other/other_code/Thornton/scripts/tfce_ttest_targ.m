function tfce_ttest_targ(pfile)
s.subs = [3:6 8:11 13:14 16:23 25:34 37:40 42:44]; % vector of subjects to process (all)
disp(s.subs)
disp(pfile)
run(pfile)

%% settings
s.inputdir = [s.searchdir s.targdir];
s.savedir = [s.rfxdir s.targdir];

tic
%% load images
targimgs = cell([length(s.targets) 1]);
for t = 1:length(s.targets)
    f = 1;
    for sub = s.subs
        fname = [s.studydir s.inputdir 's' num2dubstr(sub) '_' s.atype '_' s.targets{t} '_mean.img'];
        files(f) = dir(fname);
        f = f+1;
    end
    fn = length(files);
    for i = 1:fn
        curnii = load_nii([s.studydir s.inputdir files(i).name]);        
        svol = NaN(size(curnii.img));
        spm_smooth(curnii.img, svol, 3);
        svol(isnan(curnii.img)) = NaN;
        if i == 1
            bsize = size(curnii.img);
            imgs = NaN([bsize fn]);
        end
        imgs(:,:,:,i) = svol; 
        disp(['loaded sub ' num2str(i) '/' num2str(length(s.subs))])
    end
    mask = sum(imgs == 0 | isnan(imgs),4)==0;
    imgs(~mask) = 0;

    targimgs{t} = imgs;
end
%% perform correction
for t = 1:3
    i = mod(t,3)+1;
    targimgs1 = targimgs{t};
    targimgs2 = targimgs{i};
    [pcorr_pos,pcorr_neg] = matlab_tfce('paired',2,targimgs1,targimgs2,[],10000,2,.5,6,.1);
    curnii.img = 1-pcorr_pos;
    fname = [s.studydir s.savedir 'targ' s.targets{t} '-targ' s.targets{i} '_' s.atype '_pcorrPOS_tfce.nii'];
    save_nii(curnii,fname);
    disp(['saved ' fname])
    curnii.img = 1-pcorr_neg;
    fname = [s.studydir s.savedir 'targ' s.targets{t} '-targ' s.targets{i} '_' s.atype '_pcorrNEG_tfce.nii'];
    save_nii(curnii,fname);
    disp(['saved ' fname])
    toc
end
disp('finished!')

