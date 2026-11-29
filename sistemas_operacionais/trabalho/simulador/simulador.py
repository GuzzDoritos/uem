"""Laço de clock do simulador (uma CPU, troca de contexto sem custo)."""

from escalonadores import ALGORITMOS, deve_preemptar, escolher


def simular(processos, algoritmo, quantum=0):
    """Executa os processos até todos terminarem.

    Os processos são modificados: leia o arquivo de novo antes de outra simulação.

    Devolve um dicionário com:
      processos        a lista recebida, com os tempos preenchidos
      linha_do_tempo   pid em execução em cada ciclo (0 = CPU ociosa)
      eventos          textos descrevendo o que aconteceu
      trocas_contexto  mudanças do processo que usa a CPU
    """
    if algoritmo not in ALGORITMOS:
        raise ValueError(f"algoritmo desconhecido: {algoritmo}")
    if algoritmo == "rr" and quantum < 1:
        raise ValueError("o Round-Robin precisa de um quantum de ao menos 1 ciclo")

    prontos = []
    bloqueados = []
    linha_do_tempo = []
    eventos = []
    atual = None    # processo na CPU
    anterior = None  # último processo que usou a CPU
    usado = 0       # ciclos usados pelo atual desde que recebeu a CPU
    trocas = 0
    terminados = 0
    ciclo = 0

    while terminados < len(processos):
        # 1. processos que chegam neste ciclo (na ordem do arquivo)
        for processo in processos:
            if processo.chegada == ciclo:
                prontos.append(processo)
                eventos.append(f"[{ciclo}] P{processo.pid} chega")

        # 2. processos que terminaram a E/S (também na ordem do arquivo)
        for processo in processos:
            if processo in bloqueados and processo.fim_es == ciclo:
                bloqueados.remove(processo)
                prontos.append(processo)
                eventos.append(f"[{ciclo}] P{processo.pid} termina a E/S")

        # 3. preempção: o processo retirado vai para o fim da fila
        if atual is not None:
            if deve_preemptar(algoritmo, atual, prontos, usado, quantum):
                prontos.append(atual)
                atual = None

        # 4. se a CPU está livre, escolhe o próximo
        if atual is None and len(prontos) > 0:
            atual = escolher(algoritmo, prontos)
            usado = 0
            if atual is not anterior:
                if anterior is not None:
                    trocas += 1
                eventos.append(f"[{ciclo}] P{atual.pid} recebe a CPU")
                anterior = atual
            if atual.primeira_execucao == -1:
                atual.primeira_execucao = ciclo

        # 5. executa um ciclo
        for processo in prontos:
            processo.espera += 1

        if atual is None:
            linha_do_tempo.append(0)
        else:
            linha_do_tempo.append(atual.pid)
            atual.restante -= 1
            usado += 1

        ciclo += 1  # o que acontece abaixo vale a partir do próximo ciclo

        # 6. verifica se o surto de CPU acabou
        if atual is not None and atual.restante == 0:
            if atual.indice == len(atual.surtos) - 1:
                # era o último surto
                atual.termino = ciclo
                terminados += 1
                eventos.append(f"[{ciclo}] P{atual.pid} termina")
            else:
                duracao_es = atual.surtos[atual.indice + 1]
                atual.fim_es = ciclo + duracao_es
                atual.indice += 2
                atual.restante = atual.surtos[atual.indice]
                bloqueados.append(atual)
                eventos.append(f"[{ciclo}] P{atual.pid} inicia E/S de {duracao_es} ciclos")
            atual = None

    return {
        "processos": processos,
        "linha_do_tempo": linha_do_tempo,
        "eventos": eventos,
        "trocas_contexto": trocas,
    }
