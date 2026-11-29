"""Testes do simulador. Executar com: python testes.py"""

import os

from processo import Processo, interpretar_linha, ler_arquivo
from simulador import simular

EXEMPLO = os.path.join(os.path.dirname(os.path.abspath(__file__)), "entradas", "exemplo.txt")


def linha_do_tempo(descricoes, algoritmo, quantum=0):
    """Simula processos descritos como (chegada, surtos)."""
    processos = []
    for chegada, surtos in descricoes:
        processos.append(Processo(len(processos) + 1, chegada, surtos))
    return simular(processos, algoritmo, quantum)["linha_do_tempo"]


def testar_exemplo_de_aula():
    # exemplo resolvido do resumo de escalonamento (sem E/S)
    aula = [(0, [8]), (1, [4]), (2, [2])]
    assert linha_do_tempo(aula, "fcfs") == [1] * 8 + [2] * 4 + [3] * 2
    assert linha_do_tempo(aula, "srtn") == [1] + [2] + [3] * 2 + [2] * 3 + [1] * 7
    assert linha_do_tempo(aula, "rr", 3) == [1] * 3 + [2] * 3 + [3] * 2 + [1] * 3 + [2] + [1] * 2


def testar_entrada_e_saida():
    # CPU nos ciclos 0-2, E/S nos ciclos 3-11, volta no ciclo 12 (0 = ociosa)
    assert linha_do_tempo([(0, [3, 9, 2])], "fcfs") == [1] * 3 + [0] * 9 + [1] * 2
    # as duas E/S acontecem ao mesmo tempo
    assert len(linha_do_tempo([(0, [1, 10, 1]), (0, [1, 10, 1])], "fcfs")) == 13


def testar_ordem_da_fila():
    # quem chega entra antes do preemptado
    assert linha_do_tempo([(0, [4]), (2, [2])], "rr", 2) == [1, 1, 2, 2, 1, 1]
    # quem volta da E/S também entra antes do preemptado
    assert linha_do_tempo([(0, [1, 1, 1]), (0, [3])], "rr", 1) == [1, 2, 1, 2, 2]
    # o SRTN não preempta em caso de empate
    assert linha_do_tempo([(0, [4]), (2, [2])], "srtn") == [1, 1, 1, 1, 2, 2]


def testar_exemplo_do_enunciado():
    resultado = simular(ler_arquivo(EXEMPLO), "fcfs")
    assert resultado["processos"][1].primeira_execucao == 3
    # com um quantum enorme o RR é igual ao FCFS
    rr = simular(ler_arquivo(EXEMPLO), "rr", 10000)
    assert rr["linha_do_tempo"] == resultado["linha_do_tempo"]

    # retorno = tempo de CPU + tempo de E/S + espera
    for algoritmo, quantum in [("fcfs", 0), ("rr", 1), ("rr", 4), ("srtn", 0)]:
        resultado = simular(ler_arquivo(EXEMPLO), algoritmo, quantum)
        for p in resultado["processos"]:
            assert p.termino - p.chegada == sum(p.surtos) + p.espera


def testar_entradas_invalidas():
    for linha in ["3, 4", "0: 3, 9", "0: a", "-1: 3", "0: 0", "0:", "0: 1: 2"]:
        try:
            interpretar_linha(linha, 1)
            assert False, f"a linha {linha!r} deveria ser recusada"
        except ValueError:
            pass

    for algoritmo, quantum in [("rr", 0), ("rr", -1), ("outro", 0)]:
        try:
            linha_do_tempo([(0, [1])], algoritmo, quantum)
            assert False, f"{algoritmo} {quantum} deveria ser recusado"
        except ValueError:
            pass


testar_exemplo_de_aula()
testar_entrada_e_saida()
testar_ordem_da_fila()
testar_exemplo_do_enunciado()
testar_entradas_invalidas()
print("Todos os testes passaram.")
