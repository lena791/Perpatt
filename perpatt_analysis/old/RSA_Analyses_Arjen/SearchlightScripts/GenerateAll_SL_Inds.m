%% Returns a matrix containing the linear indices for all voxels within 
% the specified radius (radiusInVox) for each linear index (/voxel
% location) which is 1 in the provided mask. The dimensions of the space
% are derived from the mask. Invalid indices amd  

% This will use up quite some memory. If this is
% an issue, use the GenerateSingle_SL_Ind function (same repo). 

function [SLindsLinear, LinearInds, NrOfValidVoxelsPerSL] = GenerateAll_SL_Inds(radiusInVox,  mask)
% radiusInVox = 4;
% XYZdims=[100,100,100];
% mask=ones(XYZdims)==1;

XYZdims     = size(mask);
[x,y,z]     = ndgrid(1:XYZdims(1),1:XYZdims(2),1:XYZdims(3));
% Get center of the brain (just about)
refCoord    = round([XYZdims(1)/2,XYZdims(2)/2,XYZdims(3)/2]);
% Get the index of this reference coordinate
refCoordLin = sub2ind( XYZdims, refCoord(1), refCoord(2), refCoord(3) );
% Create the sphere and center it on [0,0], you can move it around by
% adding indices.
linArray    = find(sqrt((x-refCoord(1)).^2+(y-refCoord(2)).^2+(z-refCoord(3)).^2) <= radiusInVox)-refCoordLin;
clear x y z;

LinearInds   = find( mask == 1 );

% Create all possibilities where to search. You have the sphere (centered
% on [0,0]) and add all the indicies of possibile voxels in the brain (mask == 1)
% output is then the position of the sphere for all possible voxels
SLindsLinear = repmat(single(linArray),1,numel(LinearInds)) + repmat(single(LinearInds'),numel(linArray),1);
% If they are outisde the mask (brain)
SLindsLinear(SLindsLinear<1|SLindsLinear>numel(mask)) = NaN;
SLindsLinear(ismember(SLindsLinear,LinearInds)==0)    = NaN;
% Checks how many of the SL are NaN
NrOfValidVoxelsPerSL = single(sum(~isnan(SLindsLinear)));