% 
function signRankVolume = perpatt_calc_signedRank(dirData,dataName,subs,saveNii)

% Load nifti's from all participants and put them in a single matrix
cnt = 1;
for iSub = subs
    subNum = print_runName('Retrieving', iSub);
    vol = spm_read_vols(spm_vol([dirData '\sub-' subNum '\' dataName '.nii']));
    if cnt == 1
        regSize = size(vol); % So we can transform back to original size
        volPar = zeros(regSize(1)*regSize(2)*regSize(3),length(subs));
    end
    volPar(:,cnt) = vol(:);
    cnt = cnt + 1;
end

% Loop over all voxels and calculate the signed rank
volLen = length(volPar);
srVol = zeros(volLen,1,'single');
for iCal = 1:volLen
    if sum(isnan(volPar(iCal,:))) == length(subs)
        srVol(iCal,:) = NaN;
    else
        srVol(iCal,:) = signrank(volPar(iCal,:));
    end
end

signRankVolume = reshape(srVol,regSize);

if saveNii
    % Get some nifti information
    niiInfo = niftiinfo([dirData '\sub-' subNum '\' dataName '.nii']);
    niiInfo.Filename    = [dirData '\sub-' subNum '\' dataName '_SR.nii']; %[betaPath '\' niiName '_rad' num2str(slRadius) '.nii'];
    niiInfo.Filemoddate = datestr(datetime);
    niiInfo.Description = ['Signed Rank over participants for each voxel: ' dataName];

    niftiwrite(signRankVolume, niiInfo.Filename, niiInfo)

end