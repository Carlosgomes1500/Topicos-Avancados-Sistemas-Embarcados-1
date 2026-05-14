close all
clear 
clc

format long
set(0,'DefaultAxesFontName', 'Times New Roman')
set(0,'DefaultAxesFontSize', 14)
set(0,'DefaultTextFontname', 'Times New Roman')
set(0,'DefaultTextFontSize', 26)

% =========================================================================
% CONFIGURAÇÕES GERAIS (Escolha a função ZDT e a População)
% =========================================================================
nome_aluno = 'Carlos';
nome_algoritmo = 'MOLA';

% ESCOLHA A FUNÇÃO (Descomente apenas UMA)
%funcao_atual = 'ZDT1';
funcao_atual = 'ZDT2';
%funcao_atual = 'ZDT3';

fprintf('Iniciando Otimização: Algoritmo %s - Função %s\n\n', nome_algoritmo, funcao_atual);

% =========================================================================
% PARÂMETROS DO OTIMIZADOR PARA FUNÇÕES ZDT
% =========================================================================
% O padrão literário para ZDT (1, 2, 3) são 30 variáveis de decisão (D=30)
d = 2; 
LB = zeros(1, d);   % Limite inferior
UB = ones(1, d);    % Limite superior

% Conforme o Artigo do MOLA para funções ZDT:
pop = 50;           % População (Tamanho do Enxame/Pontos da Figura)
n_iter = 100;       % Número máximo de iterações

% Parâmetros internos do MOLA (Mantidos como ideais pelo autor)
ref = 0;         
IntCon = 0;         
Np = 100000;       
S_c = 1;           
Rc = 200;          % Rc = 200 (Ajustado pelo autor para ZDT)
M = 0;             
ngrid = 30;        
Nr = 100;          

% =========================================================================
% EXECUÇÃO DO MOLA
% =========================================================================
fprintf('Executando o algoritmo...\n');
tic;
[x_mola, fval_mola] = LA_optimization(@objectives, d, pop, LB, UB, ref, n_iter, Np, Rc, S_c, M, ngrid, Nr, IntCon, @constraint);
tempo_execucao = toc;
fprintf('Otimização concluída em %.2f segundos.\n\n', tempo_execucao);

% =========================================================================
% SALVANDO OS RESULTADOS PARA O GERADOR DE GRÁFICOS
% =========================================================================
% Salva o arquivo txt no formato correto: Best_Carlos_MOLA_ZDT1_Pop50.txt
arq_mola = sprintf('Best_%s_%s_%s_Pop%d.txt', nome_aluno, nome_algoritmo, funcao_atual, pop);
fid = fopen(arq_mola, 'w');

fprintf('Salvando a Fronteira de Pareto (%d soluções) em %s...\n', size(fval_mola, 1), arq_mola);
for i = 1:size(fval_mola, 1)
    % A família ZDT tem apenas 2 objetivos (f1 e f2)
    fprintf(fid, 'Objetivos: [%.6f %.6f]\n', fval_mola(i,1), fval_mola(i,2));
end
fclose(fid);

% =========================================================================
% GRÁFICO 2D DA FRONTEIRA COM TRUE PARETO FRONT
% =========================================================================
figure('Name', sprintf('Fronteira %s', funcao_atual), 'Position', [200, 200, 700, 500])
hold on; % Liga a sobreposição de gráficos

% 1. DESENHAR A FRONTEIRA VERDADEIRA (Linha Azul)
f1_true = linspace(0, 1, 1000); % Cria 1000 pontos entre 0 e 1 no eixo X

if strcmp(funcao_atual, 'ZDT1')
    f2_true = 1 - sqrt(f1_true);
    plot(f1_true, f2_true, '-b', 'LineWidth', 1.5, 'DisplayName', 'True PF');
    
elseif strcmp(funcao_atual, 'ZDT2')
    f2_true = 1 - f1_true.^2;
    plot(f1_true, f2_true, '-b', 'LineWidth', 1.5, 'DisplayName', 'True PF');
    
elseif strcmp(funcao_atual, 'ZDT3')
    f2_true = 1 - sqrt(f1_true) - (f1_true .* sin(10 * pi * f1_true));
    plot(f1_true, f2_true, '-b', 'LineWidth', 1, 'DisplayName', 'True PF');
end

% 2. DESENHAR OS RESULTADOS DO MOLA (Bolinhas Vermelhas)
plot(fval_mola(:,1), fval_mola(:,2), 'ZDataSource', '',...
    'MarkerFaceColor', [1 0 0],...  % Preenchimento Vermelho
    'MarkerEdgeColor', [0 0 0],...  % Borda Preta
    'MarkerSize', 8,...
    'Marker', 'o',...
    'LineWidth', 0.3,...
    'LineStyle', 'none',...
    'DisplayName', 'Obtained PF');

grid on; box on;
set(gcf, 'Color', 'w'); % Fundo branco

% Títulos e Legenda
titulo = sprintf('%s - Fronteira %s (Pop: %d, Iter: %d)', nome_algoritmo, funcao_atual, pop, n_iter);
title(titulo, 'fontweight', 'bold', 'FontSize', 16);
xlabel('Objetivo f_1 (Minimizar)', 'FontSize', 14, 'FontWeight', 'bold')
ylabel('Objetivo f_2 (Minimizar)', 'FontSize', 14, 'FontWeight', 'bold')

legend('Location', 'northeast', 'FontSize', 12); % Adiciona a caixinha de legenda

% Limites do gráfico para focar perfeitamente nas curvas
xlim([-0.05, 1.05]);
ylim([-0.05, 1.05]); 

fprintf('Processo Finalizado com Sucesso!\n');