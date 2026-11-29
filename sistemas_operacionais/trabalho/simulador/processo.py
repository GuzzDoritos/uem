"""Representação de um processo e leitura do arquivo de entrada."""


class Processo:
    def __init__(self, pid, chegada, surtos):
        # surtos alterna CPU e E/S: [CPU1, ES1, CPU2, ..., CPUn]
        self.pid = pid
        self.chegada = chegada
        self.surtos = surtos

        self.indice = 0            # posição do surto atual na lista
        self.restante = surtos[0]  # ciclos que faltam no surto de CPU atual
        self.fim_es = -1           # ciclo em que a E/S termina

        # usados nas métricas (-1 = ainda não aconteceu)
        self.primeira_execucao = -1
        self.termino = -1
        self.espera = 0            # ciclos passados na fila de prontos


def interpretar_linha(linha, pid):
    """Transforma '<CI>: <CPU1>, <ES1>, ..., <CPUn>' em um Processo."""
    partes = linha.split(":")
    if len(partes) != 2:
        raise ValueError("use o formato '<CI>: <CPU1>, <ES1>, ..., <CPUn>'")

    # int() gera ValueError se o texto não for um número inteiro
    chegada = int(partes[0])
    if chegada < 0:
        raise ValueError("o ciclo de início não pode ser negativo")

    surtos = []
    for texto in partes[1].split(","):
        valor = int(texto)
        if valor < 1:
            raise ValueError("os surtos devem durar ao menos 1 ciclo")
        surtos.append(valor)

    if len(surtos) % 2 == 0:
        raise ValueError("o processo deve terminar com um surto de CPU")

    return Processo(pid, chegada, surtos)


def ler_arquivo(caminho):
    """Lê o arquivo de entrada. Os processos são numerados a partir de 1."""
    processos = []
    numero_linha = 0
    # utf-8-sig aceita arquivos salvos com BOM (comum no Windows)
    arquivo = open(caminho, encoding="utf-8-sig")
    for linha in arquivo:
        numero_linha += 1
        linha = linha.strip()
        if linha == "":
            continue
        try:
            processo = interpretar_linha(linha, len(processos) + 1)
        except ValueError as erro:
            arquivo.close()
            raise ValueError(f"{caminho}, linha {numero_linha}: {erro}")
        processos.append(processo)
    arquivo.close()

    if len(processos) == 0:
        raise ValueError(f"{caminho}: nenhum processo encontrado")
    return processos
