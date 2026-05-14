function [Archive_X, Archive_F] = MOPSO(fhandle, d, n_particles, LB, UB, max_iter)
    % =====================================================================
    % 1. PARÂMETROS DO MOPSO
    % =====================================================================
    w = 0.5;                % Inércia (mantém a partícula no curso)
    c1 = 1.5;               % Coeficiente cognitivo (segue o Pbest)
    c2 = 1.5;               % Coeficiente social (segue o Gbest)
    prob_mutacao = 0.2;     % 20% de chance de mutação (Garante o Espalhamento!)
    limite_repositorio = 100; % Máximo de partículas na fronteira

    % =====================================================================
    % 2. INICIALIZAÇÃO DO ENXAME
    % =====================================================================
    X = zeros(n_particles, d);
    V = zeros(n_particles, d);
    for i = 1:d
        X(:, i) = LB(i) + (UB(i) - LB(i)) .* rand(n_particles, 1);
    end
    
    pbest_X = X;
    pbest_F = zeros(n_particles, 2); % Preparado para 2 objetivos
    for i = 1:n_particles
        pbest_F(i, :) = fhandle(X(i, :));
    end
    
    % O Arquivo inicial é o próprio enxame filtrado
    Archive_X = pbest_X;
    Archive_F = pbest_F;
    [Archive_X, Archive_F] = FiltrarPareto(Archive_X, Archive_F, limite_repositorio);

    % =====================================================================
    % 3. LOOP PRINCIPAL DE OTIMIZAÇÃO
    % =====================================================================
    for t = 1:max_iter
        for i = 1:n_particles
            
            % --- A. Escolher Líder (Gbest) do Repositório ---
            % Escolhe aleatoriamente uma das soluções da fronteira para seguir
            lider_idx = randi(size(Archive_X, 1));
            gbest = Archive_X(lider_idx, :);

            % --- B. Atualizar Velocidade e Posição ---
            V(i, :) = w * V(i, :) + ...
                      c1 * rand(1, d) .* (pbest_X(i, :) - X(i, :)) + ...
                      c2 * rand(1, d) .* (gbest - X(i, :));
            X(i, :) = X(i, :) + V(i, :);

            % --- C. Mutação (A chave para o Espalhamento em d=30) ---
            if rand() < prob_mutacao
                dim_mut = randi(d); % Escolhe uma dimensão aleatória
                X(i, dim_mut) = LB(dim_mut) + (UB(dim_mut) - LB(dim_mut)) * rand();
            end

            % --- D. Respeitar Limites de Busca ---
            X(i, :) = max(X(i, :), LB);
            X(i, :) = min(X(i, :), UB);

            % --- E. Avaliar Nova Posição ---
            fit_atual = fhandle(X(i, :));

            % --- F. Atualizar Pbest (Melhor Posição Pessoal) ---
            % Se a nova for melhor (dominar) a antiga
            if all(fit_atual <= pbest_F(i, :)) && any(fit_atual < pbest_F(i, :))
                pbest_X(i, :) = X(i, :);
                pbest_F(i, :) = fit_atual;
            % Se forem incomparáveis, cara ou coroa
            elseif rand() < 0.5 
                pbest_X(i, :) = X(i, :);
                pbest_F(i, :) = fit_atual;
            end
        end

        % --- G. Atualizar Repositório Global ---
        % Junta o arquivo antigo com os novos Pbest e filtra os melhores
        Archive_X = [Archive_X; pbest_X];
        Archive_F = [Archive_F; pbest_F];
        [Archive_X, Archive_F] = FiltrarPareto(Archive_X, Archive_F, limite_repositorio);
    end
end

% =========================================================================
% FUNÇÃO AUXILIAR: FILTRO DE PARETO
% =========================================================================
function [Arq_X, Arq_F] = FiltrarPareto(X, F, limite)
    n = size(F, 1);
    dominado = false(n, 1);
    
    % Compara todas as soluções para ver quem domina quem
    for i = 1:n
        for j = 1:n
            if i ~= j
                % Se j é menor ou igual a i em tudo, e estritamente menor em algo, i é dominado
                if all(F(j, :) <= F(i, :)) && any(F(j, :) < F(i, :))
                    dominado(i) = true;
                    break;
                end
            end
        end
    end
    
    % Mantém apenas os não dominados
    Arq_X = X(~dominado, :);
    Arq_F = F(~dominado, :);
    
    % Se o arquivo ficar muito grande, exclui alguns aleatoriamente (truncamento)
    if size(Arq_X, 1) > limite
        idx = randperm(size(Arq_X, 1), limite);
        Arq_X = Arq_X(idx, :);
        Arq_F = Arq_F(idx, :);
    end
end