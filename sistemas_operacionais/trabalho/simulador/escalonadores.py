"""Algoritmos de escalonamento.

  fcfs  primeiro a chegar, primeiro a ser servido (não preemptivo)
  rr    Round-Robin (preemptivo)
  srtn  menor tempo restante (preemptivo)

A fila de prontos é uma lista: a posição 0 é o começo da fila.
"""

ALGORITMOS = ["fcfs", "rr", "srtn"]


def escolher(algoritmo, prontos):
    """Retira da fila o processo que vai usar a CPU."""
    posicao = 0  # FCFS e RR: o primeiro da fila

    if algoritmo == "srtn":
        # procura o menor tempo restante; no empate fica o que está na frente
        for i in range(1, len(prontos)):
            if prontos[i].restante < prontos[posicao].restante:
                posicao = i

    return prontos.pop(posicao)


def deve_preemptar(algoritmo, atual, prontos, usado, quantum):
    """Diz se o processo em execução deve sair da CPU.

    usado é a quantidade de ciclos desde que ele recebeu a CPU.
    """
    if algoritmo == "rr":
        return usado >= quantum

    if algoritmo == "srtn":
        for processo in prontos:
            if processo.restante < atual.restante:
                return True

    return False  # o FCFS nunca preempta
