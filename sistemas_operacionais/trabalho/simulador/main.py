"""Linha de comando do simulador.

Uso: python main.py <entrada> <algoritmo> [quantum] [-v]
"""

import sys

from metricas import imprimir_detalhes, imprimir_relatorio
from processo import ler_arquivo
from simulador import simular

USO = "Uso: python main.py <entrada> <fcfs|rr|srtn> [quantum] [-v]"


def main():
    # evita erro com acentos quando a saída é redirecionada para um arquivo no Windows
    sys.stdout.reconfigure(encoding="utf-8")

    argumentos = sys.argv[1:]

    detalhado = False
    if "-v" in argumentos:
        detalhado = True
        argumentos.remove("-v")

    if len(argumentos) < 2 or len(argumentos) > 3:
        print(USO)
        sys.exit(1)

    entrada = argumentos[0]
    algoritmo = argumentos[1].lower()

    # o quantum é informado somente no Round-Robin
    if (algoritmo == "rr") != (len(argumentos) == 3):
        print("Informe o quantum apenas para o algoritmo rr.")
        print(USO)
        sys.exit(1)

    try:
        quantum = 0
        if algoritmo == "rr":
            quantum = int(argumentos[2])
        processos = ler_arquivo(entrada)
        resultado = simular(processos, algoritmo, quantum)
    except (OSError, ValueError) as erro:
        print(f"Erro: {erro}")
        sys.exit(1)

    if detalhado:
        imprimir_detalhes(resultado)

    titulo = f"Algoritmo: {algoritmo.upper()}"
    if algoritmo == "rr":
        titulo += f" (quantum = {quantum})"
    print(titulo)
    print()
    imprimir_relatorio(resultado)


if __name__ == "__main__":
    main()
