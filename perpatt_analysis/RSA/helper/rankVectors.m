
%% Creates a ranked vector (averages ranks for same value)
function vecRanked = rankVectors(vec)

vecSize = size(vec);
if vecSize(1) == 1 && vecSize(2) > 1
    vec = vec';
elseif vecSize(1) > 1 && vecSize(2) > 2
    error('Size error: Can only except vectors, matrix entered')
end
vLen = length(vec);

% Add index next to vector
vecNind = [vec, (1:vLen)'];
rankVec = [sortrows(vecNind,1), (1:vLen)'];

% Get the unique ranks
unqnum = unique(rankVec(:,1));

% Loop over the unique numbers and get their ranks (average if multiple)
for iRank = unqnum'
    getIndx = rankVec(rankVec(:,1) == iRank,3);
    avgRank = sum(getIndx) / length(getIndx);
    rankVec(rankVec(:,1) == iRank,3) = avgRank;
end

% Put the vector back in the original order
vecSorted = sortrows(rankVec,2);
vecRanked = vecSorted(:,3);