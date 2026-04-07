function AIC


sublist_name='sublist.txt';
sublist = textread(sublist_name,'%s','delimiter','\n');


nSubj = numel(sublist);




% which mle model

logitModel = {
    'RL_symmetric';
    'RL_asymmetric';
    'RL_asymmetric_initial';};


nModel = numel(logitModel);

% directory
dir_reg = 'modelData';
dir_fig = 'figures_manuscript';


nTrials=160;

% start to group data
for i = 1:nModel
    nameModel = logitModel{i};
    for s = 1:nSubj
        subID = sublist{s};
        switch nameModel
            case {'RL_symmetric','RL_asymmetric','RL_asymmetric_initial'}
                regFile = fullfile(dir_reg,logitModel{i}, sprintf('mle_%s_%s_%s.mat','SE', logitModel{i}, sublist{s}));
                load(regFile);

                r2 = model_info.r2;
                allData.r2{i}(s,1) = r2; % In all trials condition

                %AIC = 2*nParam + nTrial*log(mse_model)
                nParameter = numel(model_info.parameter);
                nTrial = model_info.nTrial;
                nBlock = numel(model_info.model_var);
                sse = 0;
                for b = 1:nBlock
                    sse = sse + model_info.model_var{b}.sse;
                end
                mse_model = sse/nTrial;
                aic = 2*nParameter + nTrial*log(mse_model);
                allData.aic{i}(s,1) = aic; % In all trials condition

                regFile = fullfile(dir_reg,logitModel{i}, sprintf('mle_%s_%s_%s.mat','RE', logitModel{i}, sublist{s}));
                load(regFile);

                r2 = model_info.r2;
                allData.r2{i}(s,2) = r2; % In all trials condition

                %AIC = 2*nParam + nTrial*log(mse_model)
                nParameter = numel(model_info.parameter);
                nTrial = model_info.nTrial;
                nBlock = numel(model_info.model_var);
                sse = 0;
                for b = 1:nBlock
                    sse = sse + model_info.model_var{b}.sse;
                end
                mse_model = sse/nTrial;
                aic = 2*nParameter + nTrial*log(mse_model);
                allData.aic{i}(s,2) = aic; % In all trials condition

        end
    end
end

subjData = zeros(nSubj,nModel);
for i = 1:nModel

    if size(allData.aic{i},2)==2
        subjData(:,i) = mean(allData.aic{i},2);
    else
        subjData(:,i) = allData.aic{i}(:,1);

    end

end



% bar graph


barData = mean(subjData,1);
stdData = std(subjData,1);
seData = stdData./sqrt(nSubj);
figure;
fg = fig_setting_default();
hold on
nrow = size(barData,1);
ncol = size(barData,2);
h = bar(barData);
h.FaceColor=[0.8,0.8,0.8];
e = errorbar([1:size(barData,2)], barData, seData,'LineWidth',2);
set(e, 'linestyle', 'none', 'linewidth', 2, 'color', 'k');
drawnow;

set(gca, 'XTick', [1:size(barData,2)], 'XTickLabel', {'Sym','Asym','Asym Init','Asym Init Abs','Asym Init Range','SERE Sym','SERE Asym','SERE ASym Init'});
ylabel('AIC');


hold off



% output figure
print(fullfile(dir_fig,'AIC'), '-depsc','-r1200');
print(fullfile(dir_fig,'AIC'), '-dtiff','-r1200');




% % statistics
model_comparison = [1 2;1 3;2 3];



for m = 1:size(model_comparison, 1)

    model_1 = model_comparison(m,1);
    model_2 = model_comparison(m,2);
    fprintf('%s vs %s\n', logitModel{model_1}, logitModel{model_2});
    data_1 = subjData(:,model_1);
    data_2 = subjData(:,model_2);
    [P,H]=signtest(data_1,data_2)
    %sign(X) returns 1 if the element is greater than zero, 0 if it equals zero and -1 if it is less than zero.
    %             sign_test=sign(data_2-data_1);
    %             model2win=size(find(sign_test==-1),1);
    %             %
    %             fprintf('%d vs %d\n',(nSubj-model2win), model2win);
    %             %         [h, p, ci, stats] = ttest(data_1, data_2);
    %         fprintf('t(%d)=%.3f, p=%g\n\n',stats.df, stats.tstat, p);
    %          fprintf('H=%d, p=%g\n\n',H, P);

end





