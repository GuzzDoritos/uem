"""Gera os arquivos de entrada aleatórios usados nos experimentos.

A semente é fixa, então os arquivos gerados são sempre os mesmos.
"""

import os
import random

PASTA = os.path.join(os.path.dirname(os.path.abspath(__file__)), "entradas", "geradas")
CENARIOS = ["cpu", "io", "misto"]
PROCESSOS_POR_ARQUIVO = 50
ARQUIVOS_POR_CENARIO = 10


def sortear_processo(tipo, chegada):
    """Devolve a linha de um processo do tipo "cpu" ou "io"."""
    if tipo == "cpu":  # CPU-bound: surtos longos de CPU
        cpu_min, cpu_max = 20, 60
        es_min, es_max = 1, 10
    else:              # I/O-bound: surtos curtos de CPU
        cpu_min, cpu_max = 1, 5
        es_min, es_max = 10, 40

    # o primeiro surto é sorteado antes da quantidade de surtos
    surtos = [str(random.randint(cpu_min, cpu_max))]
    quantidade = random.randint(3, 8)  # surtos de CPU
    for i in range(quantidade - 1):
        surtos.append(str(random.randint(es_min, es_max)))
        surtos.append(str(random.randint(cpu_min, cpu_max)))

    return f"{chegada}: " + ", ".join(surtos)


def gerar_linhas(cenario, quantidade, semente):
    """Devolve as linhas de um arquivo de entrada."""
    random.seed(f"{cenario}-{semente}")

    tipos = []
    for i in range(quantidade):
        if cenario != "misto":
            tipos.append(cenario)
        elif i % 2 == 0:
            tipos.append("cpu")
        else:
            tipos.append("io")
    if cenario == "misto":
        random.shuffle(tipos)  # metade de cada tipo, em ordem aleatória

    linhas = []
    chegada = 0
    for tipo in tipos:
        linhas.append(sortear_processo(tipo, chegada))
        chegada += random.randint(0, 10)  # intervalo até a próxima chegada
    return linhas


def gerar_arquivo(cenario, numero):
    """Grava um arquivo de entrada e devolve o caminho dele."""
    os.makedirs(PASTA, exist_ok=True)
    caminho = os.path.join(PASTA, f"{cenario}_{numero:02}.txt")
    arquivo = open(caminho, "w", encoding="utf-8", newline="\n")
    for linha in gerar_linhas(cenario, PROCESSOS_POR_ARQUIVO, numero):
        arquivo.write(linha + "\n")
    arquivo.close()
    return caminho


def main():
    for cenario in CENARIOS:
        for numero in range(1, ARQUIVOS_POR_CENARIO + 1):
            gerar_arquivo(cenario, numero)
    print(f"Arquivos gravados em {PASTA}")


if __name__ == "__main__":
    main()
