clear; clc; close all;

% =========================================================================
% CONFIGURAÇÕES INICIAIS
% =========================================================================
nome_aluno = 'Carlos';
nome_algoritmo = 'MOLA';
nome_funcao = 'ZDT2';

populacoes = [5, 10, 20, 30, 40, 50];
n_execucoes = 30;
n_iter = 100;

d = 2; % ATENÇÃO: Ajustado para 2 dimensões para manter consistência
LB = zeros(1, d);
UB = ones(1, d);


fprintf('--- INICIANDO ANÁLISE DO CRITÉRIO DE PARADA (MOLA) ---\n\n');

for p = 1:length(populacoes)
    pop = populacoes(p);
    nome_arquivo = sprintf('Simulacoes_%s_%s_%s_Pop%d.txt', nome_aluno, nome_algoritmo, nome_funcao, pop);
    
    % 1. LER O ARQUIVO DE TEXTO DE FORMA INTELIGENTE
    % Lê todo o conteúdo do arquivo
    texto = fileread(nome_arquivo);
    
    % Usa expressão regular para extrair os valores de F=[f1, f2]
    padrao = 'F=\[([0-9.]+), ([0-9.]+)\]';
    tokens = regexp(texto, padrao, 'tokens');
    
    if isempty(tokens)
        error('Não foi possível ler os dados do arquivo %s.', nome_arquivo);
    end
    
    % Converte os textos extraídos para números
    f_vals = zeros(length(tokens), 2);
    for i = 1:length(tokens)
        f_vals(i, 1) = str2double(tokens{i}{1});
        f_vals(i, 2) = str2double(tokens{i}{2});
    end
    
    % A métrica de convergência será a magnitude (distância até 0,0) do Best
    metric = sqrt(f_vals(:,1).^2 + f_vals(:,2).^2);
    
    % 2. APLICAR O CRITÉRIO DE PARADA
    iter_parada_runs = zeros(1, n_execucoes);
    
    for exec = 1:n_execucoes
        % Isola apenas as 100 iterações da execução atual
        inicio = (exec - 1) * n_iter + 1;
        fim = exec * n_iter;
        m_exec = metric(inicio:fim);
        
        parada = n_iter; % O padrão é ir até a iteração 100
        
        % Desliza uma "janela" de 5 iterações para checar o critério
        for t = 5:n_iter
            janela = m_exec(t-4 : t);
            desvio = std(janela);
            media = mean(janela);
            
            % Se a média for 0 para evitar divisão por zero (raro, mas seguro)
            if media == 0, media = 1e-10; end 
            
            % CRITÉRIO DO PROFESSOR: Desvio Padrão < 10% da média
            if desvio < (0.10 * media)
                parada = t;
                break; % Convergiu! Para de procurar.
            end
        end
        iter_parada_runs(exec) = parada;
    end
    
    % Calcula em qual iteração o algoritmo converge em média
    iter_convergencia = round(mean(iter_parada_runs));
    fprintf('População %d:\t Convergiu em média na Iteração %d.\n', pop, iter_convergencia);
    
    % 3. OBTER O PARETO FRONT NESSA ITERAÇÃO E SALVAR O ARQUIVO BEST
    % Rodamos o algoritmo uma última vez, parando exatamente na iteração de convergência
    % (Usamos um txt temporário para descartar o log dessa rodada extra)
    fid_temp = fopen('temp_lixo.txt', 'w');
    % Parâmetros padrão do MOLA segundo o artigo
    ref = 0.4;   % Refinamento
    Np = 10^6;   % Número de partículas da Figura de Lichtenberg
    Rc = 200;    % Raio de criação
    S_c = 1;     % Stickiness coefficient
    M = 0;       % Switching factor (0 = usa figura estática)
    ngrid = 10;  % Divisões do grid (estilo MOPSO)
    Nr = 1;      % Número de repositórios
    IntCon = []; % Sem restrições inteiras
    fnonlin = [];% Sem restrições não-lineares complexas

    % Chamada completa com os 17 argumentos na ordem correta:
    [Pareto_X, Pareto_F] = MeuMOLA_Log(@objectives, d, pop, LB, UB, ...
        ref, iter_convergencia, Np, Rc, S_c, M, ngrid, Nr, IntCon, fnonlin, fid_temp, 1);
    %[Pareto_X, Pareto_F] = MeuMOLA_Log(@objectives, d, pop, LB, UB, [], iter_convergencia, fid_temp, 1);
    fclose(fid_temp);
    delete('temp_lixo.txt'); % Apaga o lixo
    
    % Cria o arquivo definitivo do Pareto Front
    nome_best = sprintf('Best_%s_%s_%s_Pop%d.txt', nome_aluno, nome_algoritmo, nome_funcao, pop);
    fid_best = fopen(nome_best, 'w');
    
    fprintf(fid_best, 'Melhor Pareto Front - Algoritmo: %s | População: %d | Iteração de Parada: %d\n', nome_algoritmo, pop, iter_convergencia);
    fprintf(fid_best, '========================================================================================\n');
    fprintf(fid_best, 'Objetivo F1\tObjetivo F2\tVariaveis de Decisao (X1 a X30)\n');
    
    % Salva cada solução encontrada na fronteira
    for k = 1:size(Pareto_F, 1)
        fprintf(fid_best, '%.6f\t%.6f\t', Pareto_F(k, 1), Pareto_F(k, 2));
        for j = 1:d
            fprintf(fid_best, '%.4f ', Pareto_X(k, j));
        end
        fprintf(fid_best, '\n');
    end
    fclose(fid_best);
    
    fprintf('\t\t -> Pareto Front salvo em: %s\n', nome_best);
end
fprintf('\nPASSO 3 CONCLUÍDO! Todos os arquivos Best do MOPSO foram gerados.\n');

% =========================================================================
% BÔNUS: VISUALIZAR A FRENTE DE PARETO NA ITERAÇÃO DE PARADA (Pop 50)
% =========================================================================
fprintf('Gerando o gráfico da Frente de Pareto (Iteração de Parada)...\n');

figure('Name', 'MOPSO - Frente de Pareto na Parada (ZDT1)', 'Position', [200, 200, 750, 550]);
hold on; grid on; box on;

% 1. Gerar a Fronteira Verdadeira (Gabarito ZDT1)
f1_true = linspace(0, 1, 1000)';
f2_true = 1 - sqrt(f1_true);
plot(f1_true, f2_true, 'b-', 'LineWidth', 2.5, 'DisplayName', 'Fronteira Verdadeira (True PF)');

% 2. Plotar os dados do MOPSO capturados na última iteração de parada
plot(Pareto_F(:,1), Pareto_F(:,2), 'ro', 'MarkerSize', 7, 'LineWidth', 1.5, 'DisplayName', sprintf('MOPSO (Parada: %d)', iter_convergencia));

% Ajustes Estéticos do Gráfico
titulo = sprintf('Frente de Pareto na Parada - %s (%s, Pop: %d)', nome_algoritmo, nome_funcao, pop);
title(titulo, 'FontSize', 16, 'FontWeight', 'bold');
xlabel('Objetivo F1 (Minimizar)', 'FontSize', 14, 'FontWeight', 'bold');
ylabel('Objetivo F2 (Minimizar)', 'FontSize', 14, 'FontWeight', 'bold');
legend('Location', 'northeast', 'FontSize', 12);
set(gcf, 'Color', 'w');

% Define os limites para focar bem na curva
xlim([-0.05, 1.05]);
ylim([-0.05, 1.05]);

fprintf('Gráfico gerado com sucesso!\n');