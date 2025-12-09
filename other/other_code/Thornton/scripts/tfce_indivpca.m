function tfce_indivpca(pfile)

s.subs = [3:6 8:11 13:14 16:23 25:34 37:40 42:44]; % vector of subjects to process (all)
disp(s.subs)
disp(pfile)
run(pfile)

%% settings
s.inputdir = [s.searchdir s.repdir];
s.savedir = [s.rfxdir s.indivdir];

%% load individual differences
cd([s.studydir s.behavdir])
indfile = fopen('indivs.csv');
inddata = textscan(indfile, '%f%f%f%f%f', 'delimiter', ',', 'headerlines', 1);
tic
for d = 1:length(s.inddiffs) % 4 individual differences
    disp(['starting ' s.inddiffs{d} ' analysis'])
    % read in individual difference measure
    for i = 1:length(s.subs)
        cov(i) = inddata{d+1}(i);
    end
    
    % load mean images
    i = 1;
    for sub = s.subs
        files(i) = dir([s.studydir s.inputdir 's' num2dubstr(sub) '_' s.atype '_mean.img']);
        i = i+1;
    end
    fn = length(files);
    for i = 1:fn
	disp(['loading file ' files(i).name])
        curnii = load_nii([s.studydir s.inputdir files(i).name]);        
        svol = NaN(size(curnii.img));
        spm_smooth(curnii.img, svol, 3);
        svol(isnan(curnii.img)) = NaN;
        if i == 1
            bsize = size(curnii.img);
            imgs = NaN([bsize fn]);
        end
        imgs(:,:,:,i) = svol; 
        disp(i)
    end
    mask = sum(imgs == 0 | isnan(imgs),4)==0;
    imgs(~mask) = 0;

    cd([s.studydir s.savedir])
    
    % perform correction
    [pcorr_pos,pcorr_neg] = matlab_tfce('correlation',2,imgs,[],cov,10000,2,.5,6,.1);
    curnii.img = 1-pcorr_pos;
    fname = [s.studydir s.savedir s.atype '_pcorrPOS_tfce_ind' s.inddiffs{d} '.nii'];
    save_nii(curnii, fname);
    disp(['saved ' fname])
    curnii.img = 1-pcorr_neg;
    fname = [s.studydir s.savedir s.atype '_pcorrNEG_tfce_ind' s.inddiffs{d} '.nii'];
    save_nii(curnii, fname);
    disp(['saved ' fname])
    toc
    cd(s.studydir)
    
    % load images for each PC
%    for p = 1:4 % 4 PCs
%        i = 1;
%        for sub = s.subs
%            files(i) = dir([s.studydir s.inputdir 's' num2dubstr(sub) '_' s.atype '_pc' num2dubstr(p) '.img']);
%            i = i+1;
%        end
%        fn = length(files);
%        for i = 1:fn
%            curnii = load_nii([s.studydir s.inputdir files(i).name]);        
%            svol = NaN(size(curnii.img));
%            spm_smooth(curnii.img, svol, 3);
%            svol(isnan(curnii.img)) = NaN;
%            if i == 1
%                bsize = size(curnii.img);
%                imgs = NaN([bsize fn]);
%            end
%            imgs(:,:,:,i) = svol; 
%            disp(i)
%        end
%        mask = sum(imgs == 0 | isnan(imgs),4)==0;
%        imgs(~mask) = 0;
%
%        cd([s.studydir s.savedir])
%
%        % perform correction
%        [pcorr_pos,pcorr_neg] = matlab_tfce('correlation',2,imgs,[],cov,10000,2,.5,6,.1);
%        curnii.img = 1-pcorr_pos;
%    	fname = [s.studydir s.savedir s.atype '_pcorrPOS_tfce_ind' s.inddiffs{d} '_pc' num2dubstr(p) '.nii'];
%        save_nii(curnii, fname);
%    	disp(['saved ' fname])
%        curnii.img = 1-pcorr_neg;
%    	fname = [s.studydir s.savedir s.atype '_pcorrNEG_tfce_ind' s.inddiffs{d} '_pc' num2dubstr(p) '.nii'];
%        save_nii(curnii, fname);
%    	disp(['saved ' fname])
%        toc
%        cd(s.studydir)
%    end
end
