import os
import pandas as pd
import matplotlib.pyplot as plt
import numpy as np

# Configurações Iniciais
nome_aluno = 'Carlos'
nome_algoritmo = 'MOLA'
nome_funcao = 'ZDT1' # Certifique-se de que é a mesma usada no Passo 1 (ex: ZDT1, ZDT4)

populacoes = [5, 10, 20, 30, 40, 50]
nomes_metricas = ['C_index', 'Hypervolume', 'GD', 'IGD', 'Spacing', 'Spread']
titulos_metricas = ['C-index', 'Hypervolume', 'GD', 'IGD', 'Spacing', 'Spread']

# Garante que o Python procura os arquivos na mesma pasta do script
script_dir = os.path.dirname(os.path.abspath(__file__))
os.chdir(script_dir)

print('Lendo os arquivos de Métricas para gerar os Boxplots...')

# Coletando os dados
dados_totais = []

for pop in populacoes:
    nome_arquivo = f'Metricas_{nome_aluno}_{nome_algoritmo}_{nome_funcao}_Pop{pop}.txt'
    
    if not os.path.isfile(nome_arquivo):
        print(f'Aviso: Arquivo {nome_arquivo} não encontrado. Execute o Passo 1 atualizado no MATLAB primeiro.')
        continue
    
    # Lê o arquivo txt que foi gerado pelo MATLAB separado por tabulações
    try:
        df = pd.read_csv(nome_arquivo, sep='\t')
        df['População'] = pop
        dados_totais.append(df)
    except Exception as e:
        print(f"Erro ao ler {nome_arquivo}: {e}")

if not dados_totais:
    print("Nenhum dado encontrado para gerar os gráficos. O programa será encerrado.")
    exit()

# Combina todos os arquivos em uma única tabela (DataFrame)
df_final = pd.concat(dados_totais, ignore_index=True)

# Remove valores infinitos ou corrompidos (NaN)
df_final.replace([np.inf, -np.inf], np.nan, inplace=True)
df_final.dropna(inplace=True)

# =========================================================================
# GERAR OS GRÁFICOS DE BOXPLOT
# =========================================================================
# Cria uma janela com grade de gráficos 2x3
fig, axes = plt.subplots(2, 3, figsize=(15, 10))
fig.suptitle(f'Comparação das Métricas Multi-Objetivo por População ({nome_algoritmo} - {nome_funcao})', fontsize=16, fontweight='bold')

# Achata a matriz de sub-gráficos para iterar mais fácil num loop de 1 a 6
axes = axes.flatten()

for i, metrica in enumerate(nomes_metricas):
    ax = axes[i]
    
    # Agrupa os valores de cada métrica para cada população no formato de lista de listas
    dados_boxplot = []
    for pop in populacoes:
        valores = df_final[df_final['População'] == pop][metrica].values
        dados_boxplot.append(valores)
        
    # Cria o boxplot customizado similar ao estilo do MATLAB
    box = ax.boxplot(dados_boxplot, 
                     patch_artist=True, # Permite colorir por dentro
                     tick_labels=populacoes, # Rótulos do eixo X (necessita matplotlib >= 3.4. Para antigos use 'labels')
                     boxprops=dict(facecolor='lightblue', color='blue', alpha=0.4),
                     capprops=dict(color='blue'),
                     whiskerprops=dict(color='blue', linestyle='--'),
                     flierprops=dict(color='red', markeredgecolor='red', marker='*', markersize=6),
                     medianprops=dict(color='green', linewidth=2))
               
    # Ajustes estéticos
    ax.set_title(titulos_metricas[i], fontsize=12, fontweight='bold')
    ax.set_xlabel('População')
    ax.grid(True, linestyle='--', alpha=0.7)
    
    if i == 0 or i == 3: # Adiciona o nome do eixo Y apenas no primeiro gráfico da linha (esquerda)
        ax.set_ylabel('Valor da Métrica')

# Ajusta o espaçamento para que os gráficos não fiquem colados no título
plt.tight_layout(rect=[0, 0.03, 1, 0.95]) 

# =========================================================================
# SALVAR ESTATÍSTICAS (MÉDIA, MÁXIMO E MÍNIMO)
# =========================================================================
print('\nCalculando e salvando as estatísticas (média, máximo, mínimo)...')
arquivo_estatisticas = f'Estatisticas_Metricas_{nome_aluno}_{nome_algoritmo}_{nome_funcao}.txt'

# Calcula média, máximo e mínimo agrupando por população
df_estatisticas = df_final.groupby('População')[nomes_metricas].agg(['mean', 'max', 'min'])

# Achata os nomes das colunas multinível do pandas para ficar mais amigável
df_estatisticas.columns = [f'{col[0]}_{col[1].capitalize()}' for col in df_estatisticas.columns]

# Salva no arquivo (adiciona cabeçalho amigável)
with open(arquivo_estatisticas, 'w') as f:
    f.write(f'Estatisticas (Media, Max, Min) das Metricas ({nome_algoritmo} - {nome_funcao})\n')
    f.write('='*120 + '\n')
df_estatisticas.to_csv(arquivo_estatisticas, sep='\t', float_format='%.6f', mode='a')

print(f'Estatísticas salvas com sucesso no arquivo: {arquivo_estatisticas}')

plt.show()

print('Gráficos de Boxplot gerados com sucesso!')
