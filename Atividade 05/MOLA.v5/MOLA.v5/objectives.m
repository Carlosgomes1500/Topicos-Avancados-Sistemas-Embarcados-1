function f = objectives(x)
% Funções de teste multiobjetivo ZDT1, ZDT2, ZDT3 e ZDT4.
global NOME_FUNCAO;

[pop, n] = size(x); % pop = tamanho da população, n = número de variáveis

% Primeiro objetivo é comum a todas (x1)
f1 = x(:, 1);

if isempty(NOME_FUNCAO)
    NOME_FUNCAO = 'ZDT2'; % Fallback caso não seja setado
end

switch NOME_FUNCAO
    case 'ZDT1'
        % ZDT1: Fronteira convexa
        g = 1 + (9 / (n - 1)) * sum(x(:, 2:n), 2);
        h = 1 - sqrt(f1 ./ g);
        
    case 'ZDT2'
        % ZDT2: Fronteira côncava
        g = 1 + (9 / (n - 1)) * sum(x(:, 2:n), 2);
        h = 1 - (f1 ./ g).^2;
        
    case 'ZDT3'
        % ZDT3: Fronteira desconexa
        g = 1 + (9 / (n - 1)) * sum(x(:, 2:n), 2);
        h = 1 - sqrt(f1 ./ g) - (f1 ./ g) .* sin(10 * pi * f1);
        
    case 'ZDT4'
        % ZDT4: Multimodal (Muitos ótimos locais)
        g = 1 + 10 * (n - 1) + sum(x(:, 2:n).^2 - 10 * cos(4 * pi * x(:, 2:n)), 2);
        h = 1 - sqrt(f1 ./ g);
        
    otherwise
        error('Função %s não implementada em objectives.m', NOME_FUNCAO);
end

% Segundo objetivo
f2 = g .* h;

% Retorno dos dois objetivos
f = [f1, f2];
end