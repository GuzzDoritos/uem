"""Roda todos os algoritmos nas entradas geradas e grava as médias.

A saída vai para a tela e para resultados/medias.csv.
"""

import os
import sys

from gerar_entradas import ARQUIVOS_POR_CENARIO, CENARIOS, gerar_arquivo
from metricas import calcular
from processo import ler_arquivo
from simulador import simular

PASTA = os.path.join(os.path.dirname(os.path.abspath(__file__)), "resultados")

# (algoritmo, quantum); o quantum 0 indica que o algoritmo não usa quantum
CONFIGURACOES = [("fcfs", 0), ("rr", 1), ("rr", 2), ("rr", 4), ("rr", 8),
                 ("rr", 16), ("rr", 32), ("rr", 64), ("srtn", 0)]

METRICAS = ["total_ciclos", "vazao", "resposta_media", "retorno_medio",
            "espera_media", "uso_cpu", "trocas_contexto"]


def media_dos_arquivos(arquivos, algoritmo, quantum):
    """Simula cada arquivo e devolve a média de cada métrica."""
    somas = {}
    for nome in METRICAS:
        somas[nome] = 0

    for caminho in arquivos:
        resultado = simular(ler_arquivo(caminho), algoritmo, quantum)
        valores = calcular(resultado)
        for nome in METRICAS:
            somas[nome] += valores[nome]

    medias = {}
    for nome in METRICAS:
        medias[nome] = somas[nome] / len(arquivos)
    return medias


def main():
    # evita erro com acentos quando a saída é redirecionada para um arquivo no Windows
    sys.stdout.reconfigure(encoding="utf-8")

    os.makedirs(PASTA, exist_ok=True)
    saida = open(os.path.join(PASTA, "medias.csv"), "w", encoding="utf-8")
    saida.write("cenario,algoritmo,quantum," + ",".join(METRICAS) + "\n")

    for cenario in CENARIOS:
        arquivos = []
        for numero in range(1, ARQUIVOS_POR_CENARIO + 1):
            arquivos.append(gerar_arquivo(cenario, numero))

        print(f"\nCenário: {cenario}")
        print("config.        vazão  resposta   retorno    espera    trocas")

        for algoritmo, quantum in CONFIGURACOES:
            medias = media_dos_arquivos(arquivos, algoritmo, quantum)

            nome = algoritmo
            texto_quantum = ""
            if quantum > 0:
                nome = f"{algoritmo} q={quantum}"
                texto_quantum = str(quantum)

            print(f"{nome:10}{medias['vazao']:10.5f}{medias['resposta_media']:10.1f}"
                  f"{medias['retorno_medio']:10.1f}{medias['espera_media']:10.1f}"
                  f"{medias['trocas_contexto']:10.1f}")

            saida.write(f"{cenario},{algoritmo},{texto_quantum}")
            for metrica in METRICAS:
                saida.write(f",{medias[metrica]:.6f}")
            saida.write("\n")

    saida.close()
    print(f"\nMédias gravadas em {PASTA}")


if __name__ == "__main__":
    main()
