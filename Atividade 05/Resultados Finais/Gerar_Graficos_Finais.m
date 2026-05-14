clear; clc; close all;

% =========================================================================
% DADOS EXTRAÍDOS DAS SIMULAÇÕES (ZDT1)
% =========================================================================
% 1. Generational Distance (GD) - Menor é melhor
populacoes = [5, 10, 20, 30, 40, 50];

GD_MOPSO = [96.720301, 83.867972, 69.866521, 60.188250, 54.162593, 48.419555];
GD_MOLA  = [94.432367, 82.753924, 62.185132, 40.971067, 35.348634, 28.348081];;

% 2. Inverted Generational Distance (IGD) - Menor é melhor
IGD_MOPSO = [0.089137, 0.080252, 0.057253, 0.0550060, 0.052413, 0.051846]
IGD_MOLA  = [0.050131, 0.042498, 0.041077, 0.023094, 0.019526, 0.019067];

% 3. Spacing (SP) - Menor é melhor 
% Nota: Valores Infinitos (Inf) foram convertidos para NaN
SP_MOPSO = [126.282273, 111.752521, 94.614681, 88.449146, 75.684405, 65.553527];
SP_MOLA  = [121.503243,93.344832, 92.414135, 80.677839, 67.192866, 62.782400];

% 4. Maximum Spread (MS) - Maior é melhor
MS_MOPSO = [1.510140, 1.479294, 1.469147, 1.455932, 1.447188, 1.431613];
MS_MOLA  = [3.312486, 3.111084, 2.600864, 2.425646, 2.275869, 2.257348];

% 5. Hipervolume (HV) - Maior é melhor
HV_MOPSO = [2.968869, 1.580277, 0.154661, 0.200007, 0.141422, 0.152224];
HV_MOLA  = [2.109239, 1.576756, 0.004136, 0.029507, 0.050241, 0.034523];

% 6. C-Index (Porcentagem de Dominação) - Maior é melhor
C_MOPSO_domina = [23.08, 25.00, 0.00, 0.00, 21.43, 0.00];
C_MOLA_domina  = [93.75, 95, 91.0, 95.92, 97.37, 94.87];


% =========================================================================
% CONFIGURAÇÃO VISUAL E PLOTAGEM
% =========================================================================
figure('Name', 'Comparação de Métricas: MOPSO vs MOLA', 'Position', [100, 100, 1200, 800]);

% Cores e Estilos
cor_mopso = [0, 0.4470, 0.7410]; % Azul
cor_mola  = [0.8500, 0.3250, 0.0980]; % Laranja
linha_mopso = '-o';
linha_mola  = '-s';

% --- 1. GD ---
subplot(2, 3, 1); hold on; grid on; box on;
plot(populacoes, GD_MOPSO, linha_mopso, 'LineWidth', 2, 'Color', cor_mopso, 'MarkerFaceColor', cor_mopso);
plot(populacoes, GD_MOLA, linha_mola, 'LineWidth', 2, 'Color', cor_mola, 'MarkerFaceColor', cor_mola);
title('Generational Distance (GD)', 'FontWeight', 'bold');
ylabel('Valor (Menor é Melhor)');
xlabel('Tamanho da População');

% --- 2. IGD ---
subplot(2, 3, 2); hold on; grid on; box on;
plot(populacoes, IGD_MOPSO, linha_mopso, 'LineWidth', 2, 'Color', cor_mopso, 'MarkerFaceColor', cor_mopso);
plot(populacoes, IGD_MOLA, linha_mola, 'LineWidth', 2, 'Color', cor_mola, 'MarkerFaceColor', cor_mola);
title('Inverted Gen. Distance (IGD)', 'FontWeight', 'bold');
ylabel('Valor (Menor é Melhor)');
xlabel('Tamanho da População');
legend({'MOPSO', 'MOLA'}, 'Location', 'best');

% --- 3. Spacing ---
subplot(2, 3, 3); hold on; grid on; box on;
plot(populacoes, SP_MOPSO, linha_mopso, 'LineWidth', 2, 'Color', cor_mopso, 'MarkerFaceColor', cor_mopso);
plot(populacoes, SP_MOLA, linha_mola, 'LineWidth', 2, 'Color', cor_mola, 'MarkerFaceColor', cor_mola);
title('Spacing (SP)', 'FontWeight', 'bold');
ylabel('Valor (Menor é Melhor)');
xlabel('Tamanho da População');

% --- 4. Spread ---
subplot(2, 3, 4); hold on; grid on; box on;
plot(populacoes, MS_MOPSO, linha_mopso, 'LineWidth', 2, 'Color', cor_mopso, 'MarkerFaceColor', cor_mopso);
plot(populacoes, MS_MOLA, linha_mola, 'LineWidth', 2, 'Color', cor_mola, 'MarkerFaceColor', cor_mola);
title('Maximum Spread (MS)', 'FontWeight', 'bold');
ylabel('Valor (Maior é Melhor)');
xlabel('Tamanho da População');

% --- 5. Hipervolume ---
subplot(2, 3, 5); hold on; grid on; box on;
plot(populacoes, HV_MOPSO, linha_mopso, 'LineWidth', 2, 'Color', cor_mopso, 'MarkerFaceColor', cor_mopso);
plot(populacoes, HV_MOLA, linha_mola, 'LineWidth', 2, 'Color', cor_mola, 'MarkerFaceColor', cor_mola);
title('Hipervolume (HV)', 'FontWeight', 'bold');
ylabel('Valor (Maior é Melhor)');
xlabel('Tamanho da População');

% --- 6. C-Index (Gráfico de Barras Agrupadas) ---
subplot(2, 3, 6); hold on; grid on; box on;
barras = bar(populacoes, [C_MOPSO_domina', C_MOLA_domina']);
barras(1).FaceColor = cor_mopso;
barras(2).FaceColor = cor_mola;
title('C-Index (% de Dominação)', 'FontWeight', 'bold');
ylabel('Soluções Dominadas (%)');
xlabel('Tamanho da População');
legend({'MOPSO domina MOLA', 'MOLA domina MOPSO'}, 'Location', 'best');

% Fundo branco para ficar perfeito no relatório
set(gcf, 'Color', 'w');
sgtitle('Análise Comparativa: MOPSO vs MOLA (Função DTLZ2)', 'FontSize', 18, 'FontWeight', 'bold');

fprintf('Dashboard de gráficos gerado com sucesso!\n');