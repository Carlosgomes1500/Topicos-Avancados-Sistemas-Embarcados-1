clear; clc; close all;

% Garante que o MATLAB está na mesma pasta do script
caminho_script = fileparts(mfilename('fullpath'));
if ~isempty(caminho_script)
    cd(caminho_script);
end

% Configurações Iniciais
nome_aluno = 'Carlos';
nome_algoritmo = 'MOLA'; % Agora lendo os arquivos do MOLA

% ESCOLHA A FUNÇÃO AQUI: 'ZDT1', 'ZDT2', 'ZDT3' ou 'ZDT4'
nome_funcao = 'ZDT4';

populacoes = [5, 10, 20, 30, 40, 50];
n_iter = 100;

% Configurações da Janela do Gráfico
figure('Name', 'MOLA - Simulações vs Iterações', 'Position', [150, 150, 800, 600]);
hold on; grid on; box on;
cores = lines(length(populacoes)); 

fprintf('Lendo os arquivos .txt do MOLA e gerando o gráfico...\n');

for p = 1:length(populacoes)
    pop = populacoes(p);
    nome_arquivo = sprintf('Simulacoes_%s_%s_%s_Pop%d.txt', nome_aluno, nome_algoritmo, nome_funcao, pop);

    fid = fopen(nome_arquivo, 'r');
    if fid == -1
        error('Arquivo %s não encontrado.', nome_arquivo);
    end

    fgetl(fid); % Pula o cabeçalho

    % Lê os dados numéricos
    dados = textscan(fid, '%f %f %f %*[^\n]', 'Delimiter', '\t');
    fclose(fid);

    iteracoes_lidas = dados{2};
    simulacoes_lidas = dados{3};

    % Calcula a média das 30 execuções para cada iteração
    media_simulacoes = zeros(1, n_iter);
    for i = 1:n_iter
        idx = (iteracoes_lidas == i); 
        media_simulacoes(i) = mean(simulacoes_lidas(idx));
    end

    % Plota a linha da população atual
    plot(1:n_iter, media_simulacoes, 'LineWidth', 2.5, 'Color', cores(p,:), ...
        'DisplayName', sprintf('População %d', pop));
end

% Ajustes estéticos
titulo = sprintf('Média de Simulações por Iteração (%s - %s)', nome_algoritmo, nome_funcao);
title(titulo, 'FontSize', 16, 'FontWeight', 'bold');
xlabel('Número da Iteração', 'FontSize', 14, 'FontWeight', 'bold');
ylabel('Quantidade Média de Simulações Acumuladas', 'FontSize', 14, 'FontWeight', 'bold');
legend('Location', 'northwest', 'FontSize', 12);
set(gcf, 'Color', 'w');

fprintf('Gráfico do MOLA gerado com sucesso!\n\n');