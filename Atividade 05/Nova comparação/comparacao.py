import numpy as np
import matplotlib.pyplot as plt
import os

def carregar_metricas(caminho_arquivo):
    """
    Lê os arquivos de texto de métricas fornecidos.
    Ignora as duas primeiras linhas (título e separador) e usa a 3ª como cabeçalho.
    """
    with open(caminho_arquivo, 'r', encoding='utf-8') as f:
        linhas = f.readlines()
        
    # A terceira linha possui os cabeçalhos das colunas
    cabecalhos = linhas[2].strip().split()
    
    # Carrega os dados numéricos a partir da 4ª linha
    dados = np.genfromtxt(caminho_arquivo, skip_header=3)
    
    # Cria um dicionário associando o nome da coluna ao seu respectivo array de dados
    metricas = {}
    for i, col in enumerate(cabecalhos):
        metricas[col] = dados[:, i]
        
    return metricas

def plotar_comparacao_metricas(metricas_mopso, metricas_mola, problema_nome):
    """
    Plota um gráfico individual para cada uma das métricas médias entre os dois algoritmos.
    """
    # Definindo as 6 métricas presentes nos arquivos para plotagem
    metricas = ['C-index_Media', 'Hypervolume_Media', 'GD_Media', 
                'IGD_Media', 'Spacing_Media', 'Spread_Media']
    
    # Cria uma grade de 2 linhas por 3 colunas para acomodar todas as métricas
    fig, axes = plt.subplots(2, 3, figsize=(18, 10))
    fig.suptitle(f'Comparação de Desempenho: MOPSO vs MOLA ({problema_nome})', fontsize=16, fontweight='bold')
    axes = axes.flatten() # Transforma a matriz 2x3 em uma lista linear de 6 eixos
    populacao = metricas_mola['Populacao']
    
    for i, metrica in enumerate(metricas):
        ax = axes[i]
        nome_metrica = metrica.replace('_Media', '')
        
        # Plotando MOPSO: linha para a média e área sombreada para (Min, Max)
        ax.plot(populacao, metricas_mopso[metrica], marker='o', color='blue', label='MOPSO', linewidth=2)
        ax.fill_between(populacao, metricas_mopso[f'{nome_metrica}_Min'], metricas_mopso[f'{nome_metrica}_Max'], color='blue', alpha=0.15)
        
        # Plotando MOLA: linha para a média e área sombreada para (Min, Max)
        ax.plot(populacao, metricas_mola[metrica], marker='^', color='red', label='MOLA', linewidth=2)
        ax.fill_between(populacao, metricas_mola[f'{nome_metrica}_Min'], metricas_mola[f'{nome_metrica}_Max'], color='red', alpha=0.15)
        
        # Adicionando contexto se a métrica deve ser maximizada ou minimizada
        if nome_metrica == 'Hypervolume':
            ax.set_title(f'Comparação: {nome_metrica} Médio\n(Maior é melhor)', fontsize=13)
        else:
            ax.set_title(f'Comparação: {nome_metrica} Médio\n(Menor é melhor)', fontsize=13)
            
        ax.set_xlabel('Tamanho da População', fontsize=11)
        ax.set_ylabel(nome_metrica, fontsize=11)
        ax.legend()
        ax.grid(True, linestyle=':', alpha=0.6)
    
    plt.tight_layout()
    fig.subplots_adjust(top=0.92) # Ajusta o topo para o título principal não sobrepor
    plt.show()

def main():
    print("Iniciando a leitura e comparação das métricas...\n")
    
    problemas = ['ZDT1', 'ZDT2', 'ZDT3', 'ZDT4']
    
    for problema in problemas:
        print(f"Analisando métricas do problema {problema}...")
        arquivo_mola = f"Estatisticas_Metricas_Carlos_MOLA_{problema}.txt"
        arquivo_mopso = f"Estatisticas_Metricas_Carlos_MOPSO_{problema}.txt"
        
        # Verifica se os arquivos existem antes de tentar ler
        if not os.path.exists(arquivo_mola) or not os.path.exists(arquivo_mopso):
            print(f"  -> Aviso: Arquivos para {problema} não encontrados. Pulando...\n")
            continue
            
        # 1. Carregar os dados
        metricas_mola = carregar_metricas(arquivo_mola)
        metricas_mopso = carregar_metricas(arquivo_mopso)
        
        # 2. Plotar as comparações
        plotar_comparacao_metricas(metricas_mopso, metricas_mola, problema)
        print(f"  -> Gráficos do {problema} analisados.\n")

if __name__ == '__main__':
    main()
