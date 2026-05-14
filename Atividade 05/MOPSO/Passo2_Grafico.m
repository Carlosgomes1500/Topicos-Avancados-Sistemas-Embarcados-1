clear; clc; close all;

% Configurações Iniciais
nome_aluno = 'Carlos';
nome_algoritmo = 'MOPSO';
nome_funcao = 'ZDT1';

populacoes = [5, 10, 20, 30, 40, 50];
n_iter = 100;

% Configurações da Janela do Gráfico
figure('Name', 'Simulacoes vs Iteracoes', 'Position', [150, 150, 800, 600]);
hold on; grid on; box on;
cores = lines(length(populacoes)); % Gera cores diferentes para cada linha

fprintf('Lendo os arquivos .txt e gerando o gráfico...\n');

for p = 1:length(populacoes)
    pop = populacoes(p);
    nome_arquivo = sprintf('Simulacoes_%s_%s_%s_Pop%d.txt', nome_aluno, nome_algoritmo, nome_funcao, pop);

    % Abre o arquivo de texto para leitura
    fid = fopen(nome_arquivo, 'r');
    if fid == -1
        error('Arquivo %s não encontrado. Rode o Passo 1 primeiro!', nome_arquivo);
    end

    fgetl(fid); % Pula a linha do cabeçalho

    % Lê apenas as 3 primeiras colunas numéricas e ignora o texto do "Best"
    dados = textscan(fid, '%f %f %f %*[^\n]', 'Delimiter', '\t');
    fclose(fid);

    iteracoes_lidas = dados{2};
    simulacoes_lidas = dados{3};

    % Calcula a média das 30 execuções para cada iteração
    media_simulacoes = zeros(1, n_iter);
    for i = 1:n_iter
        idx = (iteracoes_lidas == i); % Encontra onde a iteração é 'i'
        media_simulacoes(i) = mean(simulacoes_lidas(idx));
    end

    % Plota a linha da população atual
    plot(1:n_iter, media_simulacoes, 'LineWidth', 2.5, 'Color', cores(p,:), ...
        'DisplayName', sprintf('População %d', pop));
end

% Ajustes estéticos do gráfico
titulo = sprintf('Média de Simulações por Iteração (%s - %s)', nome_algoritmo, nome_funcao);
title(titulo, 'FontSize', 16, 'FontWeight', 'bold');
xlabel('Número da Iteração', 'FontSize', 14, 'FontWeight', 'bold');
ylabel('Quantidade Média de Simulações Acumuladas', 'FontSize', 14, 'FontWeight', 'bold');
legend('Location', 'northwest', 'FontSize', 12);
set(gcf, 'Color', 'w'); % Fundo branco

fprintf('Gráfico gerado com sucesso! Salve esta imagem para o seu relatório.\n\n');