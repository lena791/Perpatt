% packages

addpath('/jukebox/tamir/pkg/spm12');
addpath('/jukebox/tamir/pkg/spm12w');
addpath('/jukebox/tamir/pkg/NIfTI');

% paths
studydir = '/scratch/miriamw/mstarg_share/';
maskdir = 'rfx/mstarg_nofiltmask/targs/';
crossdir = 'crossbrain/mstarg_nofiltmask/';
maskname = 'targ_mstarg_nofiltmask_pcorr_tfce.nii';

% load mask
mask = spm_read_vols(spm_vol([studydir maskdir maskname])) > .95;
nvox = sum(mask(:));

% load crossbrains and analyze
crossfiles = dir([studydir crossdir '*all*']);
nsub = length(crossfiles);

avgsim = NaN(2775,nsub);
for i = 1:nsub
    disp(['loading subject ' num2str(i) ])
    load([studydir crossdir crossfiles(i).name]);
    srchs = crossbrain_all(mask);
    sm = NaN(length(srchs{1}),nvox);
    for v = 1:nvox
        sm(:,v) = srchs{v};
    end
    avgsim(:,i) = mean(sm,2);
end
csvwrite('avgsim.csv',avgsim);
disp('Finished!')