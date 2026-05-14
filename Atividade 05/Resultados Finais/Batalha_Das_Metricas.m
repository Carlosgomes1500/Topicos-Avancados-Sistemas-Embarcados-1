clear; clc; close all;

fprintf('==============================================================\n');
fprintf('          BATALHA FINAL: MOPSO vs MOLA (ZDT1)\n');
fprintf('==============================================================\n\n');

nome_aluno = 'Carlos';
funcao = 'ZDT1';
populacoes = [5, 10, 20, 30, 40, 50];

% 1. GERAR A FRONTEIRA VERDADEIRA (ZDT1) PARA COMPARAÇÃO
f1_true = linspace(0, 1, 1000)';
f2_true = 1 - sqrt(f1_true);
True_PF = [f1_true, f2_true];

% Ponto de Referência para o Hipervolume (ZDT1 varia de 0 a 1)
ref_point = [1.2, 1.2]; 

for p = 1:length(populacoes)
    pop = populacoes(p);
    fprintf('\n--------------------------------------------------------------\n');
    fprintf('                    POPULAÇÃO: %d\n', pop);
    fprintf('--------------------------------------------------------------\n');
    
    % Nomes dos arquivos
    arq_mopso = sprintf('Best_%s_MOPSO_%s_Pop%d.txt', nome_aluno, funcao, pop);
    arq_mola  = sprintf('Best_%s_MOLA_%s_Pop%d.txt', nome_aluno, funcao, pop);
    
    % Ler os Paretos
    try
        PF_MOPSO = LerPareto(arq_mopso);
        PF_MOLA  = LerPareto(arq_mola);
    catch
        fprintf('Erro: Arquivos da Pop %d não encontrados na pasta!\n', pop);
        continue;
    end
    
    % Calcular Métricas MOPSO
    [GD_mopso, IGD_mopso, SP_mopso, MS_mopso, HV_mopso] = CalcularMetricas(PF_MOPSO, True_PF, ref_point);
    
    % Calcular Métricas MOLA
    [GD_mola, IGD_mola, SP_mola, MS_mola, HV_mola] = CalcularMetricas(PF_MOLA, True_PF, ref_point);
    
    % Calcular C-Index (Comparação Direta)
    C_MOPSO_domina_MOLA = CalcularCIndex(PF_MOPSO, PF_MOLA);
    C_MOLA_domina_MOPSO = CalcularCIndex(PF_MOLA, PF_MOPSO);
    
    % Imprimir Tabela
    fprintf('%-20s | %-15s | %-15s\n', 'MÉTRICA', 'MOPSO', 'MOLA');
    fprintf('---------------------|-----------------|-----------------\n');
    fprintf('%-20s | %-15.6f | %-15.6f\n', 'GD (Menor é melhor)', GD_mopso, GD_mola);
    fprintf('%-20s | %-15.6f | %-15.6f\n', 'IGD(Menor é melhor)', IGD_mopso, IGD_mola);
    fprintf('%-20s | %-15.6f | %-15.6f\n', 'Spacing (Menor=Melhor)', SP_mopso, SP_mola);
    fprintf('%-20s | %-15.6f | %-15.6f\n', 'Spread (Maior=Melhor)', MS_mopso, MS_mola);
    fprintf('%-20s | %-15.6f | %-15.6f\n', 'Hipervolume (Maior=Melhor)', HV_mopso, HV_mola);
    fprintf('---------------------|-----------------|-----------------\n');
    fprintf('C-INDEX: MOPSO domina %.2f%% das soluções do MOLA.\n', C_MOPSO_domina_MOLA * 100);
    fprintf('C-INDEX: MOLA domina %.2f%% das soluções do MOPSO.\n', C_MOLA_domina_MOPSO * 100);
end
fprintf('\n================== ANÁLISE CONCLUÍDA ==================\n');

% =========================================================================
% FUNÇÕES AUXILIARES
% =========================================================================

function PF = LerPareto(filename)
    % Abre o arquivo, pula as 3 linhas de cabeçalho e lê os objetivos F1 e F2
    fid = fopen(filename, 'r');
    fgetl(fid); fgetl(fid); fgetl(fid);
    dados = textscan(fid, '%f %f %*[^\n]');
    fclose(fid);
    PF = [dados{1}, dados{2}];
end

function [GD, IGD, SP, MS, HV] = CalcularMetricas(obt_PF, true_PF, ref_point)
    n_obt = size(obt_PF, 1);
    n_true = size(true_PF, 1);

    % 1. GD (Generational Distance)
    dist_GD = zeros(n_obt, 1);
    for i = 1:n_obt
        diff = true_PF - repmat(obt_PF(i,:), n_true, 1);
        dist_GD(i) = min(sqrt(sum(diff.^2, 2))); 
    end
    GD = sqrt(sum(dist_GD.^2)) / n_obt;

    % 2. IGD (Inverted Generational Distance)
    dist_IGD = zeros(n_true, 1);
    for i = 1:n_true
        diff = obt_PF - repmat(true_PF(i,:), n_obt, 1);
        dist_IGD(i) = min(sqrt(sum(diff.^2, 2)));
    end
    IGD = sqrt(sum(dist_IGD.^2)) / n_true;

    % 3. Spacing (SP)
    if n_obt > 1
        d_spacing = zeros(n_obt, 1);
        for i = 1:n_obt
            diff_manhattan = sum(abs(obt_PF - repmat(obt_PF(i,:), n_obt, 1)), 2);
            diff_manhattan(i) = inf; 
            d_spacing(i) = min(diff_manhattan);
        end
        d_mean = mean(d_spacing);
        SP = sqrt(sum((d_mean - d_spacing).^2) / (n_obt - 1));
    else
        SP = inf; % Penalidade se achar só 1 ponto
    end

    % 4. Maximum Spread (MS)
    max_obt = max(obt_PF);
    min_obt = min(obt_PF);
    MS = sqrt(sum((max_obt - min_obt).^2));

    % 5. Hipervolume (HV 2D)
    obt_sorted = sortrows(obt_PF, 1);
    HV = 0;
    for i = 1:size(obt_sorted, 1)
        if i == 1
            area = (ref_point(1) - obt_sorted(i, 1)) * (ref_point(2) - obt_sorted(i, 2));
        else
            area = (ref_point(1) - obt_sorted(i, 1)) * (obt_sorted(i-1, 2) - obt_sorted(i, 2));
        end
        if area > 0, HV = HV + area; end
    end
end

function c_val = CalcularCIndex(A, B)
    % Métrica C(A,B): % de soluções em B que são dominadas por A
    count = 0;
    nA = size(A,1); nB = size(B,1);
    if nB == 0 || nA == 0, c_val = 0; return; end
    
    for i = 1:nB
        b = B(i,:);
        is_dominated = false;
        for j = 1:nA
            a = A(j,:);
            if all(a <= b) && any(a < b)
                is_dominated = true;
                break;
            end
        end
        if is_dominated
            count = count + 1;
        end
    end
    c_val = count / nB;
end