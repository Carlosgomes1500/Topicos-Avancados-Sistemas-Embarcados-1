function [Archive_X, Archive_F] = MeuMOPSO(fhandle, d, n_particles, LB, UB, max_iter, fid, exec_num)
w = 0.5; c1 = 1.5; c2 = 1.5; prob_mutacao = 0.2; limite_repositorio = 100;

% Inicialização
X = zeros(n_particles, d);
V = zeros(n_particles, d);
for i = 1:d
    X(:, i) = LB(i) + (UB(i) - LB(i)) .* rand(n_particles, 1);
end

pbest_X = X;
pbest_F = zeros(n_particles, 2);
for i = 1:n_particles
    pbest_F(i, :) = fhandle(X(i, :));
end

Archive_X = pbest_X;
Archive_F = pbest_F;
[Archive_X, Archive_F] = FiltrarPareto(Archive_X, Archive_F, limite_repositorio);

% CONTADOR DE SIMULAÇÕES: Na inicialização, avaliamos toda a população
simulacoes_acumuladas = n_particles; 

% Loop Principal
for t = 1:max_iter
    % No MOPSO, cada iteração avalia toda a população novamente
    simulacoes_acumuladas = simulacoes_acumuladas + n_particles;

    for i = 1:n_particles
        lider_idx = randi(size(Archive_X, 1));
        gbest = Archive_X(lider_idx, :);

        V(i, :) = w * V(i, :) + c1 * rand(1, d) .* (pbest_X(i, :) - X(i, :)) + c2 * rand(1, d) .* (gbest - X(i, :));
        X(i, :) = X(i, :) + V(i, :);

        if rand() < prob_mutacao
            dim_mut = randi(d);
            X(i, dim_mut) = LB(dim_mut) + (UB(dim_mut) - LB(dim_mut)) * rand();
        end

        X(i, :) = max(X(i, :), LB);
        X(i, :) = min(X(i, :), UB);

        fit_atual = fhandle(X(i, :));

        if all(fit_atual <= pbest_F(i, :)) && any(fit_atual < pbest_F(i, :))
            pbest_X(i, :) = X(i, :);
            pbest_F(i, :) = fit_atual;
        elseif rand() < 0.5 
            pbest_X(i, :) = X(i, :);
            pbest_F(i, :) = fit_atual;
        end
    end

    Archive_X = [Archive_X; pbest_X];
    Archive_F = [Archive_F; pbest_F];
    [Archive_X, Archive_F] = FiltrarPareto(Archive_X, Archive_F, limite_repositorio);

    % --- ESCREVER NO ARQUIVO LOG ---
    % Pega o melhor valor atual (ex: menor F1) para registrar
    [~, best_idx] = min(Archive_F(:,1));

    % Formatando o texto como o professor pediu: Execução | Iteração | Simulações | Best
    fprintf(fid, '%d\t%d\t%d\tX=[%.4f, %.4f...] F=[%.4f, %.4f]\n', ...
        exec_num, t, simulacoes_acumuladas, ...
        Archive_X(best_idx, 1), Archive_X(best_idx, 2), ...
        Archive_F(best_idx, 1), Archive_F(best_idx, 2));
end
end

% Função auxiliar de Filtro
function [Arq_X, Arq_F] = FiltrarPareto(X, F, limite)
n = size(F, 1); dominado = false(n, 1);
for i = 1:n
    for j = 1:n
        if i ~= j
            if all(F(j, :) <= F(i, :)) && any(F(j, :) < F(i, :))
                dominado(i) = true; break;
            end
        end
    end
end
Arq_X = X(~dominado, :); Arq_F = F(~dominado, :);
if size(Arq_X, 1) > limite
    idx = randperm(size(Arq_X, 1), limite);
    Arq_X = Arq_X(idx, :); Arq_F = Arq_F(idx, :);
end
end