%% ===== User Settings =====
path_prefix = 'C:\Users\lingyil2\Desktop\fmriTest\spm'; 
TR = 3.0;  % Repetition Time

VOIs = { ...
    fullfile(path_prefix, 'VOI_mPFC_1.mat'), ...
    fullfile(path_prefix, 'VOI_PCC_1.mat'), ...
    fullfile(path_prefix, 'VOI_L IPL_1.mat'), ...
    fullfile(path_prefix, 'VOI_R IPL_1.mat')};

save_name = fullfile(path_prefix,'DCM_4ROI.mat');

%% ===== VOI =====
for i = 1:length(VOIs)
    load(VOIs{i}, 'xY');
    % only use the first primary components. Otherwise, the dimension is
    % too high
    if size(xY.y,2) > 1
        [coeff,score,~] = pca(xY.y);  % PCA
        xY.y = score(:,1);            
    end
    DCM.xY(i) = xY;
end

%% =====
n = length(DCM.xY);              % number of ROI
T = size(DCM.xY(1).y,1);         % Time step

DCM.Y.y  = cat(2, DCM.xY(:).y);  % (T × n)
DCM.Y.dt = TR;                   % TR
DCM.Y.X0 = [];
DCM.Y.Q  = spm_Ce(T*ones(1,n));  

DCM.v = T;                         
DCM.n = n;                         
DCM.Y.name = {DCM.xY.name};        

%% ===== Define the model =====
% A : fully connected (remove the self-Connectivity)
DCM.a = ones(n,n) - eye(n);

% B, C, D: resting-state --> zero
DCM.b = zeros(n,n,0);
DCM.c = zeros(n,0);
DCM.d = zeros(n,n,0);

%% ===== 4. Options =====
DCM.options.nonlinear  = 0;
DCM.options.two_state  = 0;
DCM.options.stochastic = 0;
DCM.options.centre     = 1;
DCM.options.induced    = 1;

%% Here we only use 4 ROIs to test. n = # of ROI
disp(['DCM.Y.y size: ', mat2str(size(DCM.Y.y))]);   % [T n] = [200 4]
disp(['DCM.a size:   ', mat2str(size(DCM.a))]);     % [4 4]
disp(['DCM.b size:   ', mat2str(size(DCM.b))]);     % [4 4 0]
disp(['DCM.c size:   ', mat2str(size(DCM.c))]);     % [4 0]
disp(['DCM.d size:   ', mat2str(size(DCM.d))]);     % [4 4 0]

DCM = spm_dcm_fmri_csd(DCM);

save(save_name, 'DCM');
fprintf('save the result to %s\n', save_name);

spm_dcm_review(DCM);
