function metrics = calcula_metricas_mo(Obtained_F, True_F, Ref_Point)
    % Obtained_F: N x 2 matrix of obtained Pareto front
    % True_F: M x 2 matrix of true Pareto front
    % Ref_Point: 1 x 2 vector for Hypervolume calculation
    % 
    % Returns metrics = [C_index, HV, GD, IGD, Spacing, Spread]
    
    if isempty(Obtained_F)
        metrics = [0, 0, inf, inf, inf, inf];
        return;
    end
    
    N = size(Obtained_F, 1);
    M = size(True_F, 1);
    
    % Sort Obtained_F by objective 1 (ascending)
    [~, idx] = sort(Obtained_F(:,1), 'ascend');
    sorted_F = Obtained_F(idx, :);
    
    % Sort True_F by objective 1
    [~, idx_true] = sort(True_F(:,1));
    True_F = True_F(idx_true, :);
    
    % 1. Hypervolume (HV)
    HV = 0;
    for i = 1:N
        if i < N
            w = sorted_F(i+1, 1) - sorted_F(i, 1);
        else
            w = Ref_Point(1) - sorted_F(i, 1);
        end
        h = Ref_Point(2) - sorted_F(i, 2);
        if w > 0 && h > 0
            HV = HV + w * h;
        end
    end
    
    % Pre-compute Euclidean distances manually (instead of pdist2)
    dist_OT = zeros(N, M);
    for i = 1:N
        % Calculates distance between point i from Obtained_F and all points in True_F
        diffs = bsxfun(@minus, True_F, Obtained_F(i,:));
        dist_OT(i, :) = sqrt(sum(diffs.^2, 2))';
    end
    
    % 2. Generational Distance (GD)
    min_dist_OT = min(dist_OT, [], 2); % N x 1 vector
    GD = sqrt(sum(min_dist_OT.^2)) / N;
    
    % 3. Inverted Generational Distance (IGD)
    min_dist_TO = min(dist_OT, [], 1)'; % M x 1 vector
    IGD = mean(min_dist_TO);
    
    % 4. Spacing (S)
    if N > 1
        % Calculate Manhattan distance manually (instead of pdist2 with cityblock)
        dist_manhattan = zeros(N, N);
        for i = 1:N
            diffs_manhattan = bsxfun(@minus, Obtained_F, Obtained_F(i,:));
            dist_manhattan(i, :) = sum(abs(diffs_manhattan), 2)';
        end
        
        dist_manhattan(logical(eye(N))) = inf; % ignore self distance
        d_i = min(dist_manhattan, [], 2);
        d_mean = mean(d_i);
        Spacing = sqrt(sum((d_i - d_mean).^2) / (N - 1));
    else
        Spacing = 0;
    end
    
    % 5. Spread (Delta)
    if N > 1
        % Extreme points of True PF
        Ext_T1 = True_F(1, :); % min f1
        Ext_T2 = True_F(end, :); % max f1
        
        % Extreme points of Obtained PF
        Ext_O1 = sorted_F(1, :); % min f1
        Ext_O2 = sorted_F(end, :); % max f1
        
        df = norm(Ext_T1 - Ext_O1);
        dl = norm(Ext_T2 - Ext_O2);
        
        % Euclidean distance between adjacent points in sorted Obtained PF
        d_adj = sqrt(sum((sorted_F(1:end-1, :) - sorted_F(2:end, :)).^2, 2));
        d_mean_adj = mean(d_adj);
        
        Spread = (df + dl + sum(abs(d_adj - d_mean_adj))) / (df + dl + (N - 1) * d_mean_adj);
    else
        Spread = 0;
    end
    
    % 6. c-index (Coverage C(Obtained, TruePF))
    % Fraction of TruePF points weakly dominated by at least one Obtained point
    c_index_count = 0;
    for i = 1:M
        % Check if True_F(i,:) is dominated by any Obtained_F
        dom = all(bsxfun(@le, Obtained_F, True_F(i,:)), 2);
        if any(dom)
            c_index_count = c_index_count + 1;
        end
    end
    C_index = c_index_count / M;
    
    metrics = [C_index, HV, GD, IGD, Spacing, Spread];
end
