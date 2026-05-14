% PSO
clear; clc; close all;

n = 30; % numero de particulas
dim = 2; 
max_it = 100;
lb = -100; ub = 100;

w = 0.729; c1 = 1.494; c2 = 1.494;

% Inicialização
X = lb + (ub - lb) * rand(n, dim);
V = zeros(n, dim);
pbest = X;
pbest_fit = sum(X.^2, 2);
[gbest_fit, idx] = min(pbest_fit);
gbest_pos = pbest(idx, :);

figure('Color', 'w', 'Position', [150 150 800 600]);
sgtitle('Evolução das Posições do Enxame (Sphere 2D)');
prints = [1, 10, 50, 100]; % Gerações que serão "fotografadas"
plot_idx = 1;

for t = 1:max_it
    r1 = rand(n, dim); r2 = rand(n, dim);
    
    % Atualização
    V = w*V + c1*r1.*(pbest - X) + c2*r2.*(gbest_pos - X);
    X = X + V;
    
    % Boundary Control (Essencial para o gráfico não quebrar)
    X = max(min(X, ub), lb); 
    
    % Avaliação
    fits = sum(X.^2, 2);
    update = fits < pbest_fit;
    pbest(update, :) = X(update, :);
    pbest_fit(update) = fits(update);
    
    [min_fit, min_idx] = min(pbest_fit);
    if min_fit < gbest_fit
        gbest_fit = min_fit; 
        gbest_pos = pbest(min_idx, :);
    end
    
    % Captura dos Prints
    if ismember(t, prints)
        subplot(2, 2, plot_idx);
        scatter(X(:,1), X(:,2), 40, 'b', 'filled', 'MarkerFaceAlpha', 0.6); hold on;
        scatter(gbest_pos(1), gbest_pos(2), 150, 'r', 'p', 'filled', 'MarkerEdgeColor', 'k');
        title(sprintf('Geração %d (Erro: %.2f)', t, gbest_fit));
        axis([lb ub lb ub]); 
        grid on;
        plot_idx = plot_idx + 1;
    end
end