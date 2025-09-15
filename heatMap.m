path_prefix = 'C:\Users\lingyil2\Desktop\fmriTest\spm';
load(fullfile(path_prefix, 'DCM_4ROI.mat'), 'DCM');

A_post = DCM.Ep.A;   % (nROI × nROI)
roi_names = DCM.Y.name;

disp('(A-matrix, posterior means):');
disp(array2table(A_post, 'VariableNames', roi_names, 'RowNames', roi_names));

figure;
imagesc(A_post);
colormap jet; colorbar;
title('Effective Connectivity (DCM.Ep.A)');
set(gca, 'XTick', 1:length(roi_names), 'XTickLabel', roi_names, ...
         'YTick', 1:length(roi_names), 'YTickLabel', roi_names, ...
         'FontSize', 12);
xtickangle(45);

for i = 1:length(roi_names)
    for j = 1:length(roi_names)
        text(j, i, sprintf('%.2f', A_post(i,j)), ...
            'HorizontalAlignment', 'center', 'Color', 'w', 'FontSize', 10);
    end
end
