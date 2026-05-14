clear all; clc; close all;

% Configurações do Experimento
particle_options = [5, 10, 20, 30, 40, 50];
num_runs = 30;
max_iter = 200;
dimensions = 100;
lb = -600; 
ub = 600;

% Parâmetros de inicialização apos ini
w = 1 / (2 * log(2));      % Inércia (~0.7213)
c1 = 0.5 + log(2);         % Cognitivo (~1.1931)
c2 = 0.5 + log(2);         % Social (~1.1931)

results_table = zeros(length(particle_options), 3);

figure('Color', [1 1 1]); hold on;

for p_idx = 1:length(particle_options)
    n_particles = particle_options(p_idx);
    run_best_fits = zeros(num_runs, 1);
    all_histories = zeros(num_runs, max_iter);
    
    fprintf('Processando %d partículas...\n', n_particles);
    
    for r = 1:num_runs
        X = lb + (ub - lb) * rand(n_particles, dimensions);
        V = zeros(n_particles, dimensions);
        
        pbest = X;
        pbest_fit = arrayfun(@(i) griewank_f5(X(i,:)), 1:n_particles)';
        
        [gbest_fit, g_idx] = min(pbest_fit);
        gbest_pos = pbest(g_idx, :);
        
        history = zeros(1, max_iter);
        
        % PSO
        for t = 1:max_iter
            for i = 1:n_particles
                
                %Velocidade atualizada
                r1 = rand(1, dimensions);
                r2 = rand(1, dimensions);
                V(i,:) = w * V(i,:) + c1 .* r1 .* (pbest(i,:) - X(i,:)) + ...
                         c2 .* r2 .* (gbest_pos - X(i,:));
                
                % Atualização da Posição
                X(i,:) = X(i,:) + V(i,:);
                X(i, X(i,:) < lb) = lb;
                X(i, X(i,:) > ub) = ub;
                
                %Função de Avaliação
                current_fit = griewank_f5(X(i,:));
                
                if current_fit < pbest_fit(i)
                    pbest_fit(i) = current_fit;
                    pbest(i,:) = X(i,:);
                end
            end
            
            %Atualização global best
            [min_val, min_idx] = min(pbest_fit);
            if min_val < gbest_fit
                gbest_fit = min_val;
                gbest_pos = pbest(min_idx, :);
            end
            history(t) = gbest_fit;
        end
        
        run_best_fits(r) = gbest_fit;
        all_histories(r, :) = history;
    end
    
    % Estatísticas
    results_table(p_idx, :) = [n_particles, mean(run_best_fits), std(run_best_fits)];
    
    % Plotagem da convergência média
    plot(mean(all_histories, 1), 'LineWidth', 1.5, 'DisplayName', sprintf('%d Partículas', n_particles));
end

%Formatação do Gráfico
set(gca, 'YScale', 'log');
title('Convergência PSO - Função de Griewank');
xlabel('Iterações');
ylabel('Fitness Médio (Log)');
legend('Location', 'northeast');
grid on;

%Exibição da Tabela
fprintf('\n--- RESULTADOS FINAIS ---\n');
fprintf('Partículas | Média Fitness | Desvio Padrão\n');
fprintf('-----------|---------------|---------------\n');
for i = 1:size(results_table, 1)
    fprintf('%10d | %13.4e | %13.4e\n', results_table(i,1), results_table(i,2), results_table(i,3));
end

%Função Objetivo Griewank
function y = griewank_f5(x)
    d = length(x);
    sum_part = sum(x.^2) / 4000;
    prod_part = prod(cos(x ./ sqrt(1:d)));
    y = sum_part - prod_part + 1;
end