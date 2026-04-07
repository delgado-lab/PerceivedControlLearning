function run_model_learning


sublist_name='sublist.txt';
sublist = textread(sublist_name,'%s','delimiter','\n');


nSubj = numel(sublist);


% Model name

% model_name='RL_symmetric';
% model_name='RL_asymmetric';
model_name='RL_asymmetric_initial';

%directory
dir_rebuilt_data='organized';
dirModel=fullfile('modelData', model_name);
mkdir(dirModel);


%list_stim
list_Stim=[0,1];
nStim = numel(list_Stim);
nBlock=1;
nTrial=160;

%Separate fitting for SE and RE (set the value as 1 if try fitting)
fitting_SE=0;
fitting_RE=0;


%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%% model fitting %%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%
for s=1:nSubj

    % load data
    filename=fullfile(dir_rebuilt_data,sprintf('%s_StructData',sublist{s}))
    load(filename);


    for b = 1:nBlock


        if fitting_SE==1
            % fit SE
            % normalization

            SE_rating_normal = (StructData.ConfiSE)/3; % [-3,3] -> [-1,1]


            data{b}.trial_rating = SE_rating_normal;
            trial_outcome = NaN(nTrial, nStim);
            trial_outcome(StructData.pairSE==0,1) = StructData.feedback(StructData.pairSE==0);
            trial_outcome(StructData.pairSE==1,2) = StructData.feedback(StructData.pairSE==1);
            trial_outcome(trial_outcome==0) = -1; % -1 or 1
            data{b}.trial_outcome = trial_outcome;

            data{b}.list_Stim = list_Stim;

            %
            trial_pair_Stim=NaN(nTrial, nStim);
            trial_pair_Stim(StructData.pairSE==0,1)=0;
            trial_pair_Stim(StructData.pairSE==1,2)=1;

            data{b}.trial_pair_Stim = trial_pair_Stim;


        end
        if fitting_RE==1
            %fit RE
            % normalization

            RE_rating_normal = (StructData.ConfiRE)/3; % [-3,3] -> [-1,1]

            data{b}.trial_rating = RE_rating_normal;
            trial_outcome = NaN(nTrial, nStim);
            trial_outcome(StructData.pairRE==0,1) = StructData.feedback(StructData.pairRE==0);
            trial_outcome(StructData.pairRE==1,2) = StructData.feedback(StructData.pairRE==1);
            trial_outcome(trial_outcome==0) = -1;
            data{b}.trial_outcome = trial_outcome;

            data{b}.list_Stim = list_Stim;

            trial_pair_Stim=NaN(nTrial, nStim);
            trial_pair_Stim(StructData.pairRE==0,1)=0;
            trial_pair_Stim(StructData.pairRE==1,2)=1;
            data{b}.trial_pair_Stim = trial_pair_Stim;


        end



    end


    %model fitting

    switch model_name
        case {'RL_asymmetric'}

            % parameter info
            nameParameter = {'alpha_pos', 'alpha_neg',...
                'N/A', 'N/A'};
            idx_free = [ 1, 1, 0, 0];
            lb = [ 0, 0, -1, -1];
            ub = [ 1, 1, 1, 1];
            cutinterval = [2, 2, 1, 1];

            % model
            mleModel = @(x) model_RL_asymmetric(x, data, idx_free);

            % multiple start seeds
            nParameter = numel(cutinterval);
            x0 = zeros(prod(cutinterval), nParameter);
            idx = 0;
            for i1 = 1:cutinterval(1)
                for i2 = 1:cutinterval(2)
                    for i3 = 1:cutinterval(3)
                        for i4 = 1:cutinterval(4)
                            idx = idx + 1;
                            x0(idx, :) = [...
                                lb(1)+i1*(ub(1)-lb(1))/(cutinterval(1)+1),...
                                lb(2)+i2*(ub(2)-lb(2))/(cutinterval(2)+1),...
                                lb(3)+i3*(ub(3)-lb(3))/(cutinterval(3)+1),...
                                lb(4)+i4*(ub(4)-lb(4))/(cutinterval(4)+1)];
                        end
                    end
                end
            end

        case {'RL_symmetric'}

            % parameter info
            nameParameter = {'alpha_pos', 'N/A',...
                'N/A', 'N/A'};
            idx_free = [ 1, 0, 0, 0];
            lb = [ 0, 0, -1, -1];
            ub = [ 1, 1, 1, 1];
            cutinterval = [2, 1, 1, 1];

            % model
            mleModel = @(x) model_RL_asymmetric(x, data, idx_free);

            % multiple start seeds
            nParameter = numel(cutinterval);
            x0 = zeros(prod(cutinterval), nParameter);
            idx = 0;
            for i1 = 1:cutinterval(1)
                for i2 = 1:cutinterval(2)
                    for i3 = 1:cutinterval(3)
                        for i4 = 1:cutinterval(4)
                            idx = idx + 1;
                            x0(idx, :) = [...
                                lb(1)+i1*(ub(1)-lb(1))/(cutinterval(1)+1),...
                                lb(2)+i2*(ub(2)-lb(2))/(cutinterval(2)+1),...
                                lb(3)+i3*(ub(3)-lb(3))/(cutinterval(3)+1),...
                                lb(4)+i4*(ub(4)-lb(4))/(cutinterval(4)+1)];
                        end
                    end
                end
            end

        case {'RL_asymmetric_initial';}
            % parameter info
            nameParameter = {'alpha_pos', 'alpha_neg',...
                'Ini_Stim1', 'Ini_Stim2'};
            idx_free = [ 1, 1, 1, 1];
            lb = [ 0, 0, -1, -1];
            ub = [ 1, 1, 1, 1];
            cutinterval = [2, 2, 2, 2];

            % model
            mleModel = @(x) model_RL_asymmetric(x, data, idx_free);

            % multiple start seeds
            nParameter = numel(cutinterval);
            x0 = zeros(prod(cutinterval), nParameter);
            idx = 0;
            for i1 = 1:cutinterval(1)
                for i2 = 1:cutinterval(2)
                    for i3 = 1:cutinterval(3)
                        for i4 = 1:cutinterval(4)
                            idx = idx + 1;
                            x0(idx, :) = [...
                                lb(1)+i1*(ub(1)-lb(1))/(cutinterval(1)+1),...
                                lb(2)+i2*(ub(2)-lb(2))/(cutinterval(2)+1),...
                                lb(3)+i3*(ub(3)-lb(3))/(cutinterval(3)+1),...
                                lb(4)+i4*(ub(4)-lb(4))/(cutinterval(4)+1)];
                        end
                    end
                end
            end

    end

    % fitting  % run multiple fitting at different start seeds
    fval_all = zeros(idx, 1);
    x_all = zeros(idx, nParameter);
    options = optimoptions('fmincon',...
        'Display','off',...
        'Algorithm','interior-point');
    tic
    for i = 1:idx
        [x, fval] = fmincon(@(x) mleModel(x), x0(i,:), [], [], [], [], lb, ub, [], options);
        fval_all(i,1) = fval;
        x_all(i,:) = x;
    end
    toc

    [fval_bestfit, idx_bestfit] = min(fval_all);
    x_bestfit = x_all(idx_bestfit, :);


    % generate model_var
    [sse, model_var] = mleModel(x_bestfit);
    %r_quare =1-sse/ss_total
    ss_total = 0;
    for b = 1:nBlock
        if fitting_both==1
            ss_total = ss_total +...
                sum((model_var{b}.trial_subject_rating_SE-mean(model_var{b}.trial_subject_rating_SE)).^2)+...
                sum((model_var{b}.trial_subject_rating_RE-mean(model_var{b}.trial_subject_rating_RE)).^2);
        else
            ss_total = ss_total +...
                sum((model_var{b}.trial_subject_rating-mean(model_var{b}.trial_subject_rating)).^2);
        end
    end
    model_info.r2 = 1-sse/ss_total;

    % save variable
    model_info.nTrial = nTrial*nBlock;
    model_info.nameParameter = nameParameter(idx_free==1);
    model_info.idx_free = idx_free(idx_free==1);
    model_info.nFree = sum(idx_free);
    model_info.parameter = x_bestfit(idx_free==1);

    model_info.model_var = model_var;

    % output
    if fitting_SE==1
        fittingFile = fullfile(dirModel, sprintf('mle_SE_%s_%s', model_name, sublist{s}));
    end
    if fitting_RE==1
        fittingFile = fullfile(dirModel, sprintf('mle_RE_%s_%s', model_name, sublist{s}));
    end


    save(fittingFile,'model_info');
end

