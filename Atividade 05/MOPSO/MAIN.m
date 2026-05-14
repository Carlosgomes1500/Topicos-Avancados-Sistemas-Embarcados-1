close all
clear 
clc

format long
set(0,'DefaultAxesFontName', 'Times New Roman')
set(0,'DefaultAxesFontSize', 14)
set(0,'DefaultTextFontname', 'Times New Roman')
set(0,'DefaultTextFontSize', 26)

% =========================================================================
% 1. CONFIGURAÇÕES DO PROBLEMA (ZDT1)
% =========================================================================
nome_algoritmo = 'MOPSO';
funcao_atual = 'ZDT1';

d = 30;             % 30 Variáveis de decisão (O padrão da literatura)
LB = zeros(1, d);   % Limite Inferior
UB = ones(1, d);    % Limite Superior
pop = 50;          % Tamanho da População
n_iter = 100;       % Quantidade de Iterações

fprintf('Iniciando Otimização: %s - Função %s (Dimensões: %d)\n\n', nome_algoritmo, funcao_atual, d);

% =========================================================================
% 2. CHAMADA DO ALGORITMO MOPSO
% =========================================================================
fprintf('Executando o algoritmo...\n');
tic;
% Aqui chamamos o seu novo MOPSO passando todas as variáveis
[x_mopso, fval_mopso] = MOPSO(@objectives, d, pop, LB, UB, n_iter);
tempo_execucao = toc;
fprintf('Otimização concluída em %.2f segundos.\n\n', tempo_execucao);

% =========================================================================
% 3. GRÁFICO 2D DA FRONTEIRA COM TRUE PARETO FRONT
% =========================================================================
figure('Name', sprintf('Fronteira %s', funcao_atual), 'Position', [200, 200, 700, 500])
hold on; 

% DESENHAR A FRONTEIRA VERDADEIRA (Linha Azul)
f1_true = linspace(0, 1, 1000); 
f2_true = 1 - sqrt(f1_true); % Matemática da ZDT1 verdadeira
plot(f1_true, f2_true, '-b', 'LineWidth', 1.5, 'DisplayName', 'True PF');

% DESENHAR OS RESULTADOS DO MOPSO (Bolinhas Vermelhas)
plot(fval_mopso(:,1), fval_mopso(:,2), 'ZDataSource', '',...
    'MarkerFaceColor', [1 0 0],...  % Vermelho
    'MarkerEdgeColor', [0 0 0],...  % Borda Preta
    'MarkerSize', 8,...
    'Marker', 'o',...
    'LineWidth', 0.3,...
    'LineStyle', 'none',...
    'DisplayName', 'Obtained PF');

grid on; box on;
set(gcf, 'Color', 'w'); % Fundo branco

titulo = sprintf('%s - Fronteira %s (Pop: %d, Iter: %d)', nome_algoritmo, funcao_atual, pop, n_iter);
title(titulo, 'fontweight', 'bold', 'FontSize', 16);
xlabel('Objetivo f_1 (Minimizar)', 'FontSize', 14, 'FontWeight', 'bold')
ylabel('Objetivo f_2 (Minimizar)', 'FontSize', 14, 'FontWeight', 'bold')
legend('Location', 'northeast', 'FontSize', 12); 

% Ajustar limites para ver bem a curva
xlim([-0.05, 1.05]);
ylim([-0.05, 1.05]); 

fprintf('Processo Finalizado com Sucesso!\n');