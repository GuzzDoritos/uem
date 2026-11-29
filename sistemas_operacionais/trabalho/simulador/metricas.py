"""Cálculo e impressão das métricas de uma simulação."""


def calcular(resultado):
    """Devolve um dicionário com as médias da simulação."""
    processos = resultado["processos"]
    linha_do_tempo = resultado["linha_do_tempo"]
    quantidade = len(processos)
    total_ciclos = len(linha_do_tempo)

    soma_resposta = 0
    soma_retorno = 0
    soma_espera = 0
    for p in processos:
        soma_resposta += p.primeira_execucao - p.chegada
        soma_retorno += p.termino - p.chegada
        soma_espera += p.espera

    ocupados = 0
    for pid in linha_do_tempo:
        if pid != 0:
            ocupados += 1

    return {
        "total_ciclos": total_ciclos,
        "vazao": quantidade / total_ciclos,
        "resposta_media": soma_resposta / quantidade,
        "retorno_medio": soma_retorno / quantidade,
        "espera_media": soma_espera / quantidade,
        "uso_cpu": ocupados / total_ciclos,
        "trocas_contexto": resultado["trocas_contexto"],
    }


def imprimir_detalhes(resultado):
    """Mostra os eventos e qual processo usou a CPU em cada intervalo."""
    print("Eventos:")
    for evento in resultado["eventos"]:
        print("  " + evento)

    print("\nUso da CPU (ciclo inicial - ciclo final):")
    linha_do_tempo = resultado["linha_do_tempo"]
    inicio = 0
    for ciclo in range(1, len(linha_do_tempo) + 1):
        # o intervalo acaba no fim da lista ou quando muda o processo
        if ciclo == len(linha_do_tempo) or linha_do_tempo[ciclo] != linha_do_tempo[inicio]:
            quem = "ociosa"
            if linha_do_tempo[inicio] != 0:
                quem = f"P{linha_do_tempo[inicio]}"
            print(f"  {inicio} - {ciclo - 1}: {quem}")
            inicio = ciclo
    print()


def imprimir_relatorio(resultado):
    print("processo   chegada   termino  resposta   retorno    espera")
    for p in resultado["processos"]:
        nome = f"P{p.pid}"
        resposta = p.primeira_execucao - p.chegada
        retorno = p.termino - p.chegada
        print(f"{nome:8}{p.chegada:10}{p.termino:10}{resposta:10}{retorno:10}{p.espera:10}")

    m = calcular(resultado)
    print()
    print(f"Total de ciclos:         {m['total_ciclos']}")
    print(f"Vazão (processos/ciclo): {m['vazao']:.5f}")
    print(f"Tempo de resposta médio: {m['resposta_media']:.2f}")
    print(f"Tempo de retorno médio:  {m['retorno_medio']:.2f}")
    print(f"Tempo de espera médio:   {m['espera_media']:.2f}")
    print(f"Uso da CPU:              {m['uso_cpu'] * 100:.1f}%")
    print(f"Trocas de contexto:      {m['trocas_contexto']}")
