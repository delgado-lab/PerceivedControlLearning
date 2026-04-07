function PCA_correlation



sublist_name='sublist.txt';
sublist = textread(sublist_name,'%s','delimiter','\n');
nSubj = numel(sublist);

dir_fig = 'figures_manuscript';

% need to change every time if you want to change the model
[LearningRateSE,LearningRateRE]=Fig_learningRate_script;

%read participants data
questionnaires = readtable('Control_Learning.csv', 'delimiter', ',');

% Initialize matrix
question_matrix=zeros(nSubj,16);

for s=1:nSubj
    % Convert sublist string to number for matching
    currentID = str2double(sublist{s});


    % Find subject index (using numeric comparison)
    idx = (questionnaires.SubID == currentID);

    %pair with score
    %SC1-Desirable for control
    %SC2-Derryberrys Attentional Control Scale
    %SC3-GENERAL PERCEIVED SELF-EFFICACY
    %SC4-Coping Self-Efficacy Scale
    %SC5-Locus of control
    %SC6-10-Item Self-Scoring Self-Control Scale
    %SC7-ERQ_Cognitive Reappraisal
    %SC8-ERQ_Expressive Suppression
    %SC9-AGQ_Performance approach
    %SC10-AGQ_Mastery avoidance
    %SC11-AGQ_Mastery approach
    %SC12-AGQ_Performance avoidance
    %SC13-GQ_Outcome Goal Itemclose
    %SC14-GQ_Ability Goal Item
    %SC15-GQ_Normative Goal Item
    %SC16-GQ_Learning Goal Item


    % Loop through SC1 to SC16 dynamically
    for col = 1:16
        fieldName = sprintf('SC%d', col);

        % Extract value safely
        % This works whether SC is stored as numeric or cell/string in the table
        val = questionnaires.(fieldName)(idx);
        question_matrix(s, col) = val;
    end


end


%[LearningRateSE_win,LearningRateSE_loss,LearningRateRE_win,LearningRateRE_loss]
data_matrix=[LearningRateSE(:,[1:2]),...
    LearningRateRE(:,[1:2])];


Question_type={'Desirable for control',...
    'Derryberrys Attentional Control Scale',...
    'GENERAL PERCEIVED SELF-EFFICACY',...
    'Coping Self-Efficacy Scale',...
    'Locus of control',...
    '10Item Self-Scoring Self-Control Scale',...
    'ERQ_Cognitive Reappraisal',...
    'ERQ_Expressive Suppression',...
    'AGQ_Performance approach',...
    'AGQ_Mastery avoidance',...
    'AGQ_Mastery approach',...
    'AGQ_Performance avoidance',...
    'GQ_Outcome Goal Item',...
    'GQ_Ability Goal Item',...
    'GQ_Normative Goal Item',...
    'GQ_Learning Goal Item'};


data_type={'LearningRateSE_win',...
    'LearningRateSE_loss',...
    'LearningRateRE_win',...
    'LearningRateRE_loss',...
    };


%Do the PCA to reduce dimention
Nor_question_matrix=zscore(question_matrix,0,1);
[coeff,score,latent, tsquared, explained, mu]=pca(Nor_question_matrix);
eigenvalues_pca = latent;

% 1. Extract the first two Principal Components (PC1 and PC2)
% In the 'coeff' matrix, rows represent variables and columns represent PCs
PC_loadings = coeff(:, 1:2); 

% 2. Create a Table with RowNames (Scales) and VariableNames (PC Titles)
PCA_Table = array2table(PC_loadings, ...
    'RowNames', Question_type, ...
    'VariableNames', {'PC1_SelfEfficacy_Coping', 'PC2_Achievement_Motivation'});

% 3. 在 Command Window 顯示表格
fprintf('\n--- PCA Component Loadings ---\n');
disp(PCA_Table);

% 4. Filter for high loadings (Absolute value > 0.3)
fprintf('\n--- High Loadings (> 0.3) ---\n');
high_loadings = PCA_Table(abs(PCA_Table.PC1_SelfEfficacy_Coping) > 0.3 | ...
                          abs(PCA_Table.PC2_Achievement_Motivation) > 0.3, :);
disp(high_loadings);



% ---  Parallel Analysis ---
rng('default'); % For reproducibility
nIter = 100;    % Number of random simulations (standard is 50-100)
[nSubj, nVars] = size(Nor_question_matrix);
all_random_eigenvalues = zeros(nIter, nVars);

% 1. Run multiple simulations to get a stable random baseline
for i = 1:nIter
    random_data = randn(nSubj, nVars); 
    [~, ~, rand_latent] = pca(random_data);
    all_random_eigenvalues(i, :) = rand_latent';
end

% 2. Calculate the mean (or 95th percentile) of random eigenvalues for each component
mean_random_eigenvalues = mean(all_random_eigenvalues, 1);

% 3. Plotting
num_components = nVars;
figure;
hold on;
grid on;

plot(1:num_components, eigenvalues_pca, 'bo-', 'LineWidth', 2, 'MarkerFaceColor', 'b');
% Now plotting the curve of random noise
plot(1:num_components, mean_random_eigenvalues, 'ro--', 'LineWidth', 2); 

% Add a reference line at Eigenvalue = 1 (Kaiser Criterion) for comparison
yline(1, 'k:', 'Kaiser Criterion (EV=1)');

xlabel('Component Number', 'FontName', 'Times New Roman', 'FontSize', 12);
ylabel('Eigenvalue', 'FontName', 'Times New Roman', 'FontSize', 12);
title('Scree Plot with Parallel Analysis', 'FontSize', 14);
legend('Actual Data (PCA)', 'Simulated Noise (Parallel Analysis)', 'Location', 'northeast');

set(gca, 'XTick', 1:num_components);
hold off;

% 4. Suggestion: How many components to keep?
nFactors = sum(eigenvalues_pca > mean_random_eigenvalues');
fprintf('Parallel Analysis suggests keeping %d components.\n', nFactors);

%%figure 4A
[rho,pval]=corr(score(:,1),data_matrix(:,3),'type','spearman');
figure;
fig_setting_default;
hold on
x = score(:,1);% PC1: Self-efficacy Coping Score
y = data_matrix(:,3);% Learning Rate RE win
% Linear Regression for the trend line
mdl = fitlm(x,y);
xval = linspace(min(x),max(x),100)';
[yval,yci] = predict(mdl,xval);% yci provides 95% Confidence Intervals

%  Plot Confidence Interval (Shadow)
% Standard error for boundedline: (Upper CI - Lower CI) / 2
[hl, hp] = boundedline(xval, yval, (yci(:,2)-yci(:,1))/2, 'alpha');

% Styling the regression line
set(hl, 'Color', [0.2, 0.2, 0.2], 'LineWidth', 2); 

% Styling the shaded area (Light gray for professional look)
set(hp, 'FaceColor', [0.8, 0.8, 0.8], 'FaceAlpha', 0.3);

% 5. Plot Individual Data Points
plot(x, y, ...
    'LineStyle', 'none', ...
    'Marker', 'o', ...
    'MarkerSize', 7, ...
    'MarkerEdgeColor', 'k', ...
    'MarkerFaceColor', [0.6, 0.6, 0.6]); % Gray markers for consistency


% Axis Formatting (Times New Roman)
set(gca, 'FontName', 'Times New Roman', 'FontSize', 14);
xlabel('Self-Efficacy Coping Score', 'FontSize', 16);
ylabel('Response-efficacy Learning Rate (Win)', 'FontSize', 16);

%  Significance Text (Dynamic placement)
text_str = sprintf('r = %.3f, p = %.3f', rho, pval);
% Place text in the top-left or bottom-right corner based on data range
text(min(x), max(y)*0.95, text_str, ...
    'FontName', 'Times New Roman', 'FontSize', 14, ...
    'HorizontalAlignment', 'left', 'VerticalAlignment', 'top');

hold off;

outputfile = fullfile(dir_fig, 'Figure4a');
print(outputfile, '-depsc', '-r1200');
print(outputfile, '-dtiff', '-r1200');


%%figure 4B
[rho,pval]=corr(score(:,2),data_matrix(:,4),'type','spearman');
figure;
fig_setting_default;
hold on
x = score(:,2);% PC2: Achievement motivation Score
y = data_matrix(:,4);% Learning Rate RE loss
% Linear Regression for the trend line
mdl = fitlm(x,y);
xval = linspace(min(x),max(x),100)';
[yval,yci] = predict(mdl,xval);% yci provides 95% Confidence Intervals

%  Plot Confidence Interval (Shadow)
% Standard error for boundedline: (Upper CI - Lower CI) / 2
[hl, hp] = boundedline(xval, yval, (yci(:,2)-yci(:,1))/2, 'alpha');

% Styling the regression line
set(hl, 'Color', [0.2, 0.2, 0.2], 'LineWidth', 2); 

% Styling the shaded area (Light gray for professional look)
set(hp, 'FaceColor', [0.8, 0.8, 0.8], 'FaceAlpha', 0.3);

% 5. Plot Individual Data Points
plot(x, y, ...
    'LineStyle', 'none', ...
    'Marker', 'o', ...
    'MarkerSize', 7, ...
    'MarkerEdgeColor', 'k', ...
    'MarkerFaceColor', [0.6, 0.6, 0.6]); % Gray markers for consistency


% Axis Formatting (Times New Roman)
set(gca, 'FontName', 'Times New Roman', 'FontSize', 14);
xlabel('Achievement Motivation Score', 'FontSize', 16);
ylabel('Response-efficacy Learning Rate (Loss)', 'FontSize', 16);

%  Significance Text (Dynamic placement)
text_str = sprintf('r = %.3f, p = %.3f', rho, pval);
% Place text in the top-left or bottom-right corner based on data range
text(max(x)-2, max(y)*0.95, text_str, ...
    'FontName', 'Times New Roman', 'FontSize', 14, ...
    'HorizontalAlignment', 'left', 'VerticalAlignment', 'top');

hold off;

outputfile = fullfile(dir_fig, 'Figure4b');
print(outputfile, '-depsc', '-r1200');
print(outputfile, '-dtiff', '-r1200');



