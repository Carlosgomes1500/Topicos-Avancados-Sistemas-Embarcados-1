clear all; clc; close all;

% --- Configurações do Experimento ---
particle_options = [5, 10, 20, 30, 40, 50]; 
num_runs = 30;
max_iter = 1500; % Turbo ativado para descer mais na função
dimensions = 100;
lb = -600; 
ub = 600;
vmax = 0.2 * (ub - lb); % Freio para não pular o ótimo global

% --- Parâmetros ---
w_max = 0.9; w_min = 0.4;
c1 = 1.49445; c2 = 1.49445;

% Matriz para guardar apenas: [Partículas, O Melhor Resultado Absoluto]
results_table = zeros(length(particle_options), 2); 

figure_conv = figure('Color', [1 1 1]); hold on;

for p_idx = 1:length(particle_options)
    n_particles = particle_options(p_idx);
    
    % Variável para guardar os resultados das 30 rodadas e extrair o melhor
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
        
        % --- PSO ---
        for t = 1:max_iter
            w = w_max - ((w_max - w_min) * (t / max_iter));
            
            for i = 1:n_particles
                r1 = rand(1, dimensions);
                r2 = rand(1, dimensions);
                V(i,:) = w * V(i,:) + c1 .* r1 .* (pbest(i,:) - X(i,:)) + c2 .* r2 .* (gbest_pos - X(i,:));
                
                V(i, V(i,:) > vmax) = vmax;
                V(i, V(i,:) < -vmax) = -vmax;
                
                X(i,:) = X(i,:) + V(i,:);
                X(i, X(i,:) < lb) = lb;
                X(i, X(i,:) > ub) = ub;
                
                current_fit = griewank_f5(X(i,:));
                
                if current_fit < pbest_fit(i)
                    pbest_fit(i) = current_fit;
                    pbest(i,:) = X(i,:);
                end
            end
            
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
    
    % Salva APENAS o Mínimo Absoluto encontrado nas 30 rodadas
    results_table(p_idx, :) = [n_particles, min(run_best_fits)];
    
    figure(figure_conv); 
    plot(min(all_histories, [], 1), 'LineWidth', 1.5, 'DisplayName', sprintf('%d Partículas', n_particles));
end

% --- Gráfico ---
figure(figure_conv);
set(gca, 'YScale', 'log');
title('Mínimo Global Encontrado ao Longo das Iterações');
xlabel('Iterações');
ylabel('Melhor Valor da Função (Log)');
legend('Location', 'northeast');
grid on;

% --- TABELA NO CONSOLE EXATAMENTE COMO VOCÊ PEDIU ---
fprintf('\n--- BUSCA PELO MÍNIMO GLOBAL (F5 - GRIEWANK D=100) ---\n');
fprintf('Partículas | Melhor Valor Encontrado (Mais perto do Zero)\n');
fprintf('-----------|-------------------------------------------\n');
for i = 1:size(results_table, 1)
    fprintf('%10d | %41.4e\n', results_table(i,1), results_table(i,2));
end

function y = griewank_f5(x)
    d = length(x);
    
    % 1. O Deslocamento (Shift 'o')
    % No desafio oficial CEC 2008, o vetor 'o' é carregado de um arquivo. 
    % Para o seu código rodar e simular perfeitamente, setamos ele aqui:
    o = zeros(1, d); % Ótimo global simulado na origem
    
    z = x - o; % Aplica o Shift (z = x - o)
    
    % 2. Cálculo da Griewank
    sum_part = sum(z.^2) / 4000;
    prod_part = prod(cos(z ./ sqrt(1:d)));
    
    % 3. O Bias Oficial do CEC 2008 que estava faltando!
    f_bias5 = -180; 
    
    % 4. Resultado Final (Agora com o alvo correto)
    y = sum_part - prod_part + 1 + f_bias5;
end