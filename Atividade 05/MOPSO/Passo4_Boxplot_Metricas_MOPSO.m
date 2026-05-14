clear; clc; close all;

% Garante que o MATLAB está na mesma pasta do script
caminho_script = fileparts(mfilename('fullpath'));
if ~isempty(caminho_script)
    cd(caminho_script);
end

% Configurações Iniciais
nome_aluno = 'Carlos';
nome_algoritmo = 'MOPSO'; 
nome_funcao = 'ZDT1'; % Certifique-se de que é a mesma usada no Passo 1

populacoes = [5, 10, 20, 30, 40, 50];
n_execucoes = 30;
n_pops = length(populacoes);

% Nomes das Métricas
nomes_metricas = {'C-index', 'Hypervolume', 'GD', 'IGD', 'Spacing', 'Spread'};
n_metricas = length(nomes_metricas);

% Matriz 3D para armazenar todas as métricas: (Execucao, Populacao, Metrica)
dados_metricas = zeros(n_execucoes, n_pops, n_metricas);

fprintf('Lendo os arquivos de Métricas para gerar os Boxplots...\n');

for p = 1:n_pops
    pop = populacoes(p);
    nome_arquivo = sprintf('Metricas_%s_%s_%s_Pop%d.txt', nome_aluno, nome_algoritmo, nome_funcao, pop);
    
    if ~isfile(nome_arquivo)
        warning('Arquivo %s não encontrado. Execute o Passo 1 atualizado primeiro.', nome_arquivo);
        continue;
    end
    
    % Lê os dados (pula 1 linha de cabeçalho)
    % Colunas: Execucao, C_index, Hypervolume, GD, IGD, Spacing, Spread
    fid = fopen(nome_arquivo, 'r');
    cabecalho = fgetl(fid);
    dados_lidos = fscanf(fid, '%f', [7, inf])';
    fclose(fid);
    
    % Armazena na matriz 3D
    for i = 1:size(dados_lidos, 1)
        exec_num = round(dados_lidos(i, 1));
        if exec_num >= 1 && exec_num <= n_execucoes
            dados_metricas(exec_num, p, 1:6) = dados_lidos(i, 2:7);
        end
    end
end

% =========================================================================
% GERAR OS GRÁFICOS DE BOXPLOT MANUALMENTE (Sem Toolbox)
% =========================================================================
figure('Name', sprintf('%s - Boxplots de Métricas (%s)', nome_algoritmo, nome_funcao), 'Position', [100, 100, 1200, 800]);

largura_box = 0.4;

for m = 1:n_metricas
    subplot(2, 3, m);
    hold on; grid on; box on;
    
    for p = 1:n_pops
        dados = dados_metricas(:, p, m);
        
        % Remover zeros se a execução falhou (ou for exatamente 0 e não esperado)
        % Para algumas métricas 0 pode ser válido, mas vamos focar em remover NaNs/Infs
        dados = dados(~isnan(dados) & ~isinf(dados));
        n = length(dados);
        
        if n == 0
            continue;
        end
        
        % Ordenar dados para calcular quartis manualmente
        dados_ord = sort(dados);
        
        % Quartis manuais
        if n == 1
            q1 = dados(1); med = dados(1); q3 = dados(1);
        else
            meio = floor(n/2);
            q1 = median(dados_ord(1:meio));
            med = median(dados_ord);
            q3 = median(dados_ord(ceil(n/2)+1:end));
        end
        
        iqr_val = q3 - q1;
        
        % Whiskers (1.5 * IQR)
        limite_inf = q1 - 1.5 * iqr_val;
        limite_sup = q3 + 1.5 * iqr_val;
        
        w_low = min(dados(dados >= limite_inf));
        if isempty(w_low), w_low = min(dados); end
        
        w_high = max(dados(dados <= limite_sup));
        if isempty(w_high), w_high = max(dados); end
        
        % Outliers
        outliers = dados(dados < limite_inf | dados > limite_sup);
        
        x_center = p;
        
        % Desenhar caixa (q1 até q3)
        patch([x_center-largura_box/2, x_center+largura_box/2, x_center+largura_box/2, x_center-largura_box/2], ...
              [q1, q1, q3, q3], 'b', 'FaceAlpha', 0.2, 'EdgeColor', 'b');
              
        % Desenhar Mediana
        plot([x_center-largura_box/2, x_center+largura_box/2], [med, med], 'g-', 'LineWidth', 2);
        
        % Desenhar Whiskers (linhas verticais)
        plot([x_center, x_center], [w_low, q1], 'b--');
        plot([x_center, x_center], [q3, w_high], 'b--');
        
        % Desenhar "tampas" dos whiskers
        plot([x_center-largura_box/4, x_center+largura_box/4], [w_low, w_low], 'b-');
        plot([x_center-largura_box/4, x_center+largura_box/4], [w_high, w_high], 'b-');
        
        % Desenhar Outliers
        if ~isempty(outliers)
            plot(x_center * ones(size(outliers)), outliers, 'r*', 'MarkerSize', 5);
        end
    end
    
    % Ajustar Eixo X
    xticks(1:n_pops);
    xticklabels(cellstr(num2str(populacoes')));
    xlim([0.5, n_pops + 0.5]);
    
    title(nomes_metricas{m}, 'FontSize', 12, 'FontWeight', 'bold');
    xlabel('População');
    if m == 1
        ylabel('Valor da Métrica');
    end
end

% Título Geral
sgtitle(sprintf('Comparação das Métricas Multi-Objetivo por População (%s - %s)', nome_algoritmo, nome_funcao), 'FontSize', 16, 'FontWeight', 'bold');
set(gcf, 'Color', 'w');

fprintf('Gráficos de Boxplot gerados com sucesso!\n\n');

% =========================================================================
% CALCULAR E SALVAR ESTATÍSTICAS (MÉDIA, MÁXIMO E MÍNIMO)
% =========================================================================
fprintf('Calculando as estatísticas (média, máximo, mínimo)...\n');
nome_arquivo_estatisticas = sprintf('Estatisticas_Metricas_%s_%s_%s.txt', nome_aluno, nome_algoritmo, nome_funcao);
fid_estat = fopen(nome_arquivo_estatisticas, 'w');

% Escreve o cabeçalho
fprintf(fid_estat, 'Estatisticas (Media, Max, Min) das Metricas (%s - %s)\n', nome_algoritmo, nome_funcao);
fprintf(fid_estat, '================================================================================\n');
fprintf(fid_estat, 'Populacao');
for m = 1:n_metricas
    fprintf(fid_estat, '\t%s_Media\t%s_Max\t%s_Min', nomes_metricas{m}, nomes_metricas{m}, nomes_metricas{m});
end
fprintf(fid_estat, '\n');

% Calcula e escreve os dados
for p = 1:n_pops
    fprintf(fid_estat, '%d', populacoes(p));
    for m = 1:n_metricas
        dados = dados_metricas(:, p, m);
        dados = dados(~isnan(dados) & ~isinf(dados) & dados ~= 0); % Remove valores inválidos e zeros
        if isempty(dados)
            media = 0; v_max = 0; v_min = 0;
        else
            media = mean(dados);
            v_max = max(dados);
            v_min = min(dados);
        end
        fprintf(fid_estat, '\t%.6f\t%.6f\t%.6f', media, v_max, v_min);
    end
    fprintf(fid_estat, '\n');
end

fclose(fid_estat);
fprintf('Estatísticas salvas com sucesso no arquivo: %s\n\n', nome_arquivo_estatisticas);