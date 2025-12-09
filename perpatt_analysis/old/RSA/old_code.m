% put all beta's in one matrix (NaN's for missing values)
avgBetaMat = [avgBeta{1,1}, nan(length(avgBeta{1,1}),80*31)];
for iSub = 2:32
    betaComp = avgBeta{1,iSub};
    
    for iComp = 1:length(betaComp)
        if sum(betaComp(iComp,1) == avgBetaMat(:,1)) == 1 % Index exists
            avgBetaMat(betaComp(iComp,1) == avgBetaMat(:,1), ((iSub-1)*80)+2:((iSub)*80)+1) = betaComp(iComp,2:end);
        else % Index doesn't exist
            avgBetaMat(end+1,:) = nan(1,size(avgBetaMat,2)); % Add a row of NaN's
            avgBetaMat(end,1) = betaComp(iComp,1); % Add the new voxel idx
            avgBetaMat(end, ((iSub-1)*80)+2:((iSub)*80)+1) = betaComp(iComp,2:end); 
        end
    end
end

%% Re-order Beta's based on condition for correlation
avgBetaAll = zeros(32*size(avgBetaMat,1),80);
for iSubj = 1:32
     getBeta = avgBetaMat(:,((iSubj-1)*80)+2:(iSubj*80)+1);
     avgBetaAll(((iSubj-1)*512)+1:(iSubj*512),:) = getBeta;
end
dataRDM = 1 - corr(avgBetaAll, 'rows', 'pairwise','Type','spearman');

% Plot the averaged RDM and newly Calculated RDM (should be very similar)
figure; subplot(1,2,1); imagesc(dataRDM)
subplot(1,2,2); imagesc(mean(dataRDMAll,3))

% Create a 40x40 RDM that doesn't take into account Self & Other
avgBeta40 = [avgBetaAll(:,1:40);avgBetaAll(:,41:80)];
dataRDM40 = 1 - corr(avgBeta40, 'rows', 'pairwise','Type','spearman');
dataRDM40res = reshape(dataRDM40, 40*40,1);
figure; imagesc(dataRDM40)