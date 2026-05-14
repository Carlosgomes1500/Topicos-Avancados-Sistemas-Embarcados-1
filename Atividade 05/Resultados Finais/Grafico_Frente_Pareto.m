clear; clc; close all;

% Configurações
nome_aluno = 'Carlos';
funcao = 'ZDT1';
pop = 50; % Você pode mudar para 10, 20, 30... para ver as outras!

fprintf('Gerando gráfico da Frente de Pareto para a População %d...\n', pop);

% 1. Nomes dos arquivos (certifique-se de que estão na mesma pasta)
arq_mopso = sprintf('Best_%s_MOPSO_%s_Pop%d.txt', nome_aluno, funcao, pop);
arq_mola  = sprintf('Best_%s_MOLA_%s_Pop%d.txt', nome_aluno, funcao, pop);

% Lê os arquivos usando uma função interna
try
    PF_MOPSO = LerPareto(arq_mopso);
    PF_MOLA  = LerPareto(arq_mola);
catch
    error('Arquivos não encontrados! Verifique se os arquivos "Best" da pop %d estão nesta pasta.', pop);
end

% 2. Gerar a Fronteira Verdadeira da ZDT1 (Gabarito)
f1_true = linspace(0, 1, 1000)';
f2_true = 1 - sqrt(f1_true);

% 3. Plotar o Gráfico Comparativo
figure('Name', sprintf('Frente de Pareto - Pop %d', pop), 'Position', [150, 150, 850, 600]);
hold on; grid on; box on;

% Plota a Linha Azul (Gabarito)
plot(f1_true, f2_true, 'b-', 'LineWidth', 2.5, 'DisplayName', 'Fronteira Verdadeira (True PF)');

% Plota os pontos do MOPSO (Bolinhas Vermelhas)
plot(PF_MOPSO(:,1), PF_MOPSO(:,2), 'ro', 'MarkerSize', 7, 'LineWidth', 1.5, 'DisplayName', 'MOPSO');

% Plota os pontos do MOLA (Estrelas Verdes)
plot(PF_MOLA(:,1), PF_MOLA(:,2), 'g*', 'MarkerSize', 9, 'LineWidth', 1.5, 'DisplayName', 'MOLA');

% Ajustes Estéticos
titulo = sprintf('Comparação das Frentes de Pareto (%s - População %d)', funcao, pop);
title(titulo, 'FontSize', 16, 'FontWeight', 'bold');
xlabel('Objetivo F1 (Minimizar)', 'FontSize', 14, 'FontWeight', 'bold');
ylabel('Objetivo F2 (Minimizar)', 'FontSize', 14, 'FontWeight', 'bold');
legend('Location', 'northeast', 'FontSize', 12);
set(gcf, 'Color', 'w'); % Fundo branco para relatórios

fprintf('Gráfico gerado com sucesso!\n');

% --- Função Auxiliar de Leitura ---
function PF = LerPareto(filename)
fid = fopen(filename, 'r');
% Pula as 3 primeiras linhas (Cabeçalho do seu txt)
fgetl(fid); fgetl(fid); fgetl(fid); 
% Lê apenas as duas primeiras colunas (F1 e F2)
dados = textscan(fid, '%f %f %*[^\n]');
fclose(fid);
PF = [dados{1}, dados{2}];
end