"""Monta o relatório: logotipos, gráficos, tabela e PDF.

Requer matplotlib, PyMuPDF e Google Chrome ou Microsoft Edge.
Antes, execute ../simulador/experimentos.py. Depois: python gerar_relatorio.py
O texto é editado em modelo.html; os números citados nele são digitados à mão.
"""

import csv
import os
import shutil
import subprocess
import sys

import fitz
import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt

AQUI = os.path.dirname(os.path.abspath(__file__))
SIMULADOR = os.path.join(AQUI, "..", "simulador")
FIGURAS = os.path.join(AQUI, "figuras")
CENARIOS = {"cpu": "CPU-bound", "io": "I/O-bound", "misto": "Misto"}
QUANTA = ("", "1", "4", "16", "64")  # "" corresponde a FCFS e SRTN


def numero(valor, casas=1):
    return f"{float(valor):.{casas}f}".replace(".", ",")


def nome(algoritmo, quantum):
    return algoritmo.upper() + (f" q={quantum}" if quantum else "")


def selecionar(medias, cenario):
    """Configurações do cenário que aparecem no relatório."""
    return [m for m in medias if m["cenario"] == cenario and m["quantum"] in QUANTA]


def extrair_logos():
    documento = fitz.open(os.path.join(AQUI, "..", "Especificação Trabalho.pdf"))
    imagens = documento[0].get_images(full=True)
    # ordena pela posição horizontal na página: UEM à esquerda, DIN à direita
    imagens.sort(key=lambda i: documento[0].get_image_rects(i[0])[0].x0)
    for imagem, arquivo in zip(imagens, ("logo_uem.png", "logo_din.png")):
        xref, mascara = imagem[0], imagem[1]
        figura = fitz.Pixmap(documento, xref)
        if mascara:  # recompõe a transparência
            figura = fitz.Pixmap(figura, fitz.Pixmap(documento, mascara))
        figura.save(os.path.join(FIGURAS, arquivo))


def grafico(medias, campo, rotulo, arquivo):
    """Um gráfico de barras simples para cada cenário."""
    plt.rcParams.update({"font.family": "Times New Roman", "font.size": 9})
    figura, eixos = plt.subplots(1, 3, figsize=(6.4, 2.3))
    for eixo, (cenario, titulo) in zip(eixos, CENARIOS.items()):
        linhas = selecionar(medias, cenario)
        rotulos = [nome(m["algoritmo"], m["quantum"]) for m in linhas]
        eixo.bar(rotulos, [float(m[campo]) for m in linhas], color="#777777")
        eixo.tick_params(axis="x", rotation=90)
        eixo.set_title(titulo)
    eixos[0].set_ylabel(rotulo)
    figura.tight_layout()
    figura.savefig(os.path.join(FIGURAS, arquivo), dpi=300)
    plt.close(figura)


def figura(arquivo, legenda):
    return (f'<figure><img src="figuras/{arquivo}" alt="{legenda}">'
            f"<figcaption>{legenda}</figcaption></figure>")


def tabela_resultados(medias):
    html = ["<table><caption>Tabela 2. Resultados médios por cenário</caption><thead><tr>",
            "<th>Algoritmo</th><th>Vazão</th><th>Tempo de resposta</th>",
            "<th>Tempo de retorno</th></tr></thead><tbody>"]
    for cenario, titulo in CENARIOS.items():
        html.append(f'<tr class="grupo"><td colspan="4">{titulo}</td></tr>')
        for m in selecionar(medias, cenario):
            html.append(f"<tr><td>{nome(m['algoritmo'], m['quantum'])}</td>"
                        f"<td>{numero(float(m['vazao']) * 1000, 2)}</td>"
                        f"<td>{numero(m['resposta_media'])}</td>"
                        f"<td>{numero(m['retorno_medio'])}</td></tr>")
    return "".join(html) + "</tbody></table>"


def navegador():
    candidatos = [shutil.which(n) for n in ("chrome", "google-chrome", "chromium", "msedge")]
    candidatos += [r"C:\Program Files\Google\Chrome\Application\chrome.exe",
                   r"C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe"]
    for caminho in candidatos:
        if caminho and os.path.exists(caminho):
            return caminho
    sys.exit("Chrome ou Edge não encontrado: abra relatorio.html e imprima em PDF.")


def main():
    os.makedirs(FIGURAS, exist_ok=True)
    with open(os.path.join(SIMULADOR, "resultados", "medias.csv"), encoding="utf-8") as arquivo:
        medias = list(csv.DictReader(arquivo))

    extrair_logos()
    grafico(medias, "resposta_media", "ciclos", "resposta.png")
    grafico(medias, "retorno_medio", "ciclos", "retorno.png")

    with open(os.path.join(AQUI, "modelo.html"), encoding="utf-8") as arquivo:
        html = arquivo.read()
    trechos = {
        "tabela_resultados": tabela_resultados(medias),
        "figura_resposta": figura("resposta.png", "Figura 1. Tempo de resposta médio"),
        "figura_retorno": figura("retorno.png", "Figura 2. Tempo de retorno médio"),
    }
    for chave, valor in trechos.items():
        html = html.replace("{{" + chave + "}}", valor)
    saida = os.path.join(AQUI, "relatorio.html")
    with open(saida, "w", encoding="utf-8") as arquivo:
        arquivo.write(html)

    pdf = os.path.join(AQUI, "relatorio.pdf")
    if os.path.exists(pdf):
        os.remove(pdf)  # evita dar como gerado um PDF antigo
    subprocess.run([navegador(), "--headless", "--disable-gpu", "--no-pdf-header-footer",
                    f"--print-to-pdf={pdf}", "file:///" + saida.replace("\\", "/")],
                   check=True, capture_output=True, timeout=120)
    if not os.path.exists(pdf):
        sys.exit("O navegador não gerou o PDF.")
    print(f"{pdf}: {fitz.open(pdf).page_count} páginas")


if __name__ == "__main__":
    main()
