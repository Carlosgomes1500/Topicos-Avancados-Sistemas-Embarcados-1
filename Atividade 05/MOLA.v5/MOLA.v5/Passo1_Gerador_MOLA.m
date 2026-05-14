clear; clc; close all;

% Garante que o MATLAB está na mesma pasta do script
% Isso evita o erro de "Undefined function 'MeuMOLA_Log'"
caminho_script = fileparts(mfilename('fullpath'));
if ~isempty(caminho_script)
    cd(caminho_script);
end

% =========================================================================
% CONFIGURAÇÕES INICIAIS
% =========================================================================
nome_aluno = 'Carlos';
nome_algoritmo = 'MOLA'; 

% ESCOLHA A FUNÇÃO AQUI: 'ZDT1', 'ZDT2', 'ZDT3' ou 'ZDT4'
nome_funcao = 'ZDT4';

global NOME_FUNCAO;
NOME_FUNCAO = nome_funcao;

d = 2;                  % Número de variáveis de decisão (Padrão ZDT1-3: 30, ZDT4: 10. Aqui d=2)

% Configuração de Limites (Bounds)
if strcmp(nome_funcao, 'ZDT4')
    LB = [0, -5 * ones(1, d - 1)];       
    UB = [1,  5 * ones(1, d - 1)]; 
else
    LB = zeros(1, d);       
    UB = ones(1, d);        
end
n_iter = 100;         
n_execucoes = 30;       
populacoes = [5, 10, 20, 30, 40, 50]; 

% Parâmetros internos exigidos pelo MOLA
ref = 0;         
IntCon = 0;         
Np = 100000;       
S_c = 1;           
Rc = 200;          
M = 0;             
ngrid = 30;        
Nr = 100; 

% =========================================================================
% PREPARAÇÃO DA FRONTEIRA VERDADEIRA PARA MÉTRICAS
% =========================================================================
f1_true_metrics = linspace(0, 1, 1000)';
switch nome_funcao
    case 'ZDT1'
        f2_true_metrics = 1 - sqrt(f1_true_metrics);
    case 'ZDT2'
        f2_true_metrics = 1 - f1_true_metrics.^2;
    case 'ZDT3'
        f2_true_metrics = 1 - sqrt(f1_true_metrics) - f1_true_metrics .* sin(10 * pi * f1_true_metrics);
    case 'ZDT4'
        f2_true_metrics = 1 - sqrt(f1_true_metrics);
end
True_F_all = [f1_true_metrics, f2_true_metrics];

% Remove pontos dominados do Gabarito (necessário especialmente para ZDT3)
T_dom = false(size(True_F_all,1), 1);
for i=1:size(True_F_all,1)
    dom_by = all(True_F_all <= True_F_all(i,:), 2) & any(True_F_all < True_F_all(i,:), 2);
    if any(dom_by)
        T_dom(i) = true;
    end
end
True_F_metrics = True_F_all(~T_dom, :);
Ref_Point = [2.0, 2.0]; % Ponto de referência genérico para HV (ZDT1-4)

fprintf('INICIANDO GERAÇÃO DE DADOS DO MOLA (d = %d)...\n\n', d);

for p = 1:length(populacoes)
    pop = populacoes(p);
    
    % Cria o arquivo txt com o nome no padrão exigido
    nome_arquivo = sprintf('Simulacoes_%s_%s_%s_Pop%d.txt', nome_aluno, nome_algoritmo, nome_funcao, pop);
    fid = fopen(nome_arquivo, 'w');
    
    % Arquivo para as Métricas
    nome_arquivo_metricas = sprintf('Metricas_%s_%s_%s_Pop%d.txt', nome_aluno, nome_algoritmo, nome_funcao, pop);
    fid_metricas = fopen(nome_arquivo_metricas, 'w');
    fprintf(fid_metricas, 'Execucao\tC_index\tHypervolume\tGD\tIGD\tSpacing\tSpread\n');
    
    % Cabeçalho
    fprintf(fid, 'Execucao_algoritmo\tnum_geracao_iteracao\tquantidade_simulacoes\tBest\n');
    fprintf('-> Testando População = %d (Gerando %s e %s)\n', pop, nome_arquivo, nome_arquivo_metricas);
    
    % Roda as 30 execuções
    for exec = 1:n_execucoes
        % Chama o seu motor MOLA modificado
        % Alteramos para capturar a saída [Pareto_X, Pareto_F]
        [Pareto_X, Pareto_F] = MeuMOLA_Log(@objectives, d, pop, LB, UB, ref, n_iter, Np, Rc, S_c, M, ngrid, Nr, IntCon, @constraint, fid, exec);
        
        % Calcula e Salva as Métricas
        metrics = calcula_metricas_mo(Pareto_F, True_F_metrics, Ref_Point);
        fprintf(fid_metricas, '%d\t%.6f\t%.6f\t%.6f\t%.6f\t%.6f\t%.6f\n', ...
            exec, metrics(1), metrics(2), metrics(3), metrics(4), metrics(5), metrics(6));
    end
    
    fclose(fid);
    fclose(fid_metricas);
end

fprintf('\nPASSO 1 CONCLUÍDO! Verifique sua pasta, os 6 arquivos .txt do MOLA foram gerados.\n');

% =========================================================================
% BÔNUS: VISUALIZAR A FRENTE DE PARETO MÉDIA (Última População = 50)
% =========================================================================
fprintf('Gerando o gráfico da Frente de Pareto...\n');

figure('Name', sprintf('MOLA - Frente de Pareto (%s)', nome_funcao), 'Position', [200, 200, 750, 550]);
hold on; grid on; box on;

% 1. Gerar a Fronteira Verdadeira (Gabarito ZDT)
f1_true = linspace(0, 1, 1000)';

switch nome_funcao
    case 'ZDT1'
        f2_true = 1 - sqrt(f1_true);
    case 'ZDT2'
        f2_true = 1 - f1_true.^2;
    case 'ZDT3'
        f2_true = 1 - sqrt(f1_true) - f1_true .* sin(10 * pi * f1_true);
    case 'ZDT4'
        f2_true = 1 - sqrt(f1_true);
end

if strcmp(nome_funcao, 'ZDT3')
    % ZDT3 possui frente desconexa
    plot(f1_true, f2_true, 'b.', 'MarkerSize', 5, 'DisplayName', 'Fronteira Verdadeira (True PF)');
else
    plot(f1_true, f2_true, 'b-', 'LineWidth', 2.5, 'DisplayName', 'Fronteira Verdadeira (True PF)');
end

% 2. Plotar os dados do MOLA (Estrelas Verdes) capturados na última iteração
plot(Pareto_F(:,1), Pareto_F(:,2), 'g*', 'MarkerSize', 9, 'LineWidth', 1.5, 'DisplayName', 'MOLA (Obtido)');

% Ajustes Estéticos do Gráfico
titulo = sprintf('Frente de Pareto - %s (%s, Pop: %d, d: %d)', nome_algoritmo, nome_funcao, pop, d);
title(titulo, 'FontSize', 16, 'FontWeight', 'bold');
xlabel('Objetivo F1 (Minimizar)', 'FontSize', 14, 'FontWeight', 'bold');
ylabel('Objetivo F2 (Minimizar)', 'FontSize', 14, 'FontWeight', 'bold');
legend('Location', 'northeast', 'FontSize', 12);
set(gcf, 'Color', 'w');

% Define os limites para focar bem na curva
xlim([-0.05, 1.05]);
if strcmp(nome_funcao, 'ZDT3')
    ylim([-1.2, 1.2]);
else
    ylim([-0.05, 1.05]);
end

fprintf('Gráfico gerado com sucesso!\n');