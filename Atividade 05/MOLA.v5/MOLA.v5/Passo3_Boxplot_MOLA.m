clear; clc; close all;

% Garante que o MATLAB está na mesma pasta do script
caminho_script = fileparts(mfilename('fullpath'));
if ~isempty(caminho_script)
    cd(caminho_script);
end

% Configurações Iniciais
nome_aluno = 'Carlos';
nome_algoritmo = 'MOLA'; 

% ESCOLHA A FUNÇÃO AQUI: 'ZDT1', 'ZDT2', 'ZDT3' ou 'ZDT4'
nome_funcao = 'ZDT4';

populacoes = [5, 10, 20, 30, 40, 50];
n_execucoes = 30;

% Matriz para guardar a métrica final de cada execução para cada população
% Vamos usar a distância até o ponto ideal (0,0) como métrica de "melhor convergência"
metricas_finais = zeros(n_execucoes, length(populacoes));

fprintf('Lendo os arquivos .txt do MOLA para gerar o Boxplot...\n');

for p = 1:length(populacoes)
    pop = populacoes(p);
    nome_arquivo = sprintf('Simulacoes_%s_%s_%s_Pop%d.txt', nome_aluno, nome_algoritmo, nome_funcao, pop);
    
    if ~isfile(nome_arquivo)
        warning('Arquivo %s não encontrado. Execute o Passo 1 primeiro para esta função.', nome_arquivo);
        continue;
    end
    
    fid = fopen(nome_arquivo, 'r');
    fgetl(fid); % Pula o cabeçalho
    % Lê as colunas numéricas e a string do final
    dados = textscan(fid, '%d %d %d %[^\n]', 'Delimiter', '\t');
    fclose(fid);
    
    exec_lidas = dados{1};
    textos_f = dados{4};
    
    for exec = 1:n_execucoes
        % Pega todas as linhas correspondentes a esta execução
        idx_exec = find(exec_lidas == exec);
        if isempty(idx_exec)
            continue;
        end
        
        % Pega o texto da última iteração registrada dessa execução
        ultimo_idx = idx_exec(end);
        texto_final = textos_f{ultimo_idx};
        
        % Extrai os valores F=[f1, f2] usando expressão regular (suporta notação científica e negativos)
        tokens = regexp(texto_final, 'F=\[([0-9.eE+-]+),\s*([0-9.eE+-]+)\]', 'tokens');
        if ~isempty(tokens)
            f1 = str2double(tokens{1}{1});
            f2 = str2double(tokens{1}{2});
            
            % Calcula a distância Euclidiana até a origem (0,0) - ponto ideal mínimo
            distancia_origem = sqrt(f1^2 + f2^2);
            metricas_finais(exec, p) = distancia_origem;
        end
    end
end

% =========================================================================
% GERAR O GRÁFICO DE BOXPLOT MANUALMENTE (Sem Toolbox)
% =========================================================================
figure('Name', sprintf('MOLA - Boxplot (%s)', nome_funcao), 'Position', [250, 200, 800, 550]);
hold on; grid on; box on;

largura_box = 0.4;
n_pops = length(populacoes);

for p = 1:n_pops
    dados = metricas_finais(:, p);
    
    % Remover zeros (caso não tenha lido)
    dados = dados(dados ~= 0);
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
        plot(x_center * ones(size(outliers)), outliers, 'r*', 'MarkerSize', 6);
    end
end

% Ajustar Eixo X
xticks(1:n_pops);
% Converte para array de células de strings para evitar erro em versões mais antigas
xticklabels(cellstr(num2str(populacoes')));
xlim([0.5, n_pops + 0.5]);

% Ajustes estéticos
titulo = sprintf('Boxplot de Convergência Final nas 30 Execuções\n(%s - %s)', nome_algoritmo, nome_funcao);
title(titulo, 'FontSize', 16, 'FontWeight', 'bold');
xlabel('Tamanho da População', 'FontSize', 14, 'FontWeight', 'bold');
ylabel('Distância até a Origem Mínima (0,0)', 'FontSize', 14, 'FontWeight', 'bold');
set(gcf, 'Color', 'w');

fprintf('Gráfico de Boxplot gerado com sucesso!\n\n');