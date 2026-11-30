"""Monta o relatório: figuras dos modelos, resultados das consultas e PDF.

Requer PyMuPDF e Google Chrome ou Microsoft Edge. Uso: python gerar_relatorio.py
O texto é editado em modelo.html. Os resultados das consultas são obtidos executando
../Trabalho_Eventos.sql numa adaptação para SQLite (sem CHECK, FK e índices, que não
mudam o resultado das consultas); o script original foi validado no MySQL 8.4.
"""

import html
import os
import re
import shutil
import sqlite3
import subprocess
import sys

import pymupdf

AQUI = os.path.dirname(os.path.abspath(__file__))
TRABALHO = os.path.join(AQUI, "..")
FIGURAS = os.path.join(AQUI, "figuras")
SCRIPT = os.path.join(TRABALHO, "Trabalho_Eventos.sql")

# título de cada consulta, na ordem em que aparecem no script
TITULOS = [
    "Atividades ativas da SECOMP 2026, em ordem alfabética",
    "Participantes externos, por instituição e nome",
    "Pagamentos pendentes, pelo vencimento",
    "Lista de inscritos do minicurso Python Básico",
    "Certificados emitidos",
    "Trabalhos com área temática, orientador e situação",
    "Inscritos por atividade na SECOMP 2026",
    "Participação por curso",
    "Valores recebidos e pendentes por edição",
    "Carga horária certificada por pessoa",
]
PRIMEIRA_TABELA_CONSULTA = 6  # Tabelas 1 a 5 são escritas à mão no modelo


def comandos(sql):
    """Separa o script em comandos, ignorando comentários e ';' dentro de textos."""
    lista, atual, i, aspas = [], [], 0, False
    while i < len(sql):
        c = sql[i]
        if aspas:
            atual.append(c)
            if c == "'":
                if sql[i + 1:i + 2] == "'":
                    atual.append("'")
                    i += 1
                else:
                    aspas = False
        elif c == "'":
            aspas = True
            atual.append(c)
        elif sql.startswith("--", i):
            while i < len(sql) and sql[i] != "\n":
                i += 1
            continue
        elif c == ";":
            lista.append("".join(atual).strip())
            atual = []
        else:
            atual.append(c)
        i += 1
    return [c for c in lista + ["".join(atual).strip()] if c]


def executar():
    """Executa o script em SQLite e devolve as contagens por tabela e as consultas."""
    banco = sqlite3.connect(":memory:")
    consultas = []
    with open(SCRIPT, encoding="utf-8") as arquivo:
        lista = comandos(arquivo.read())
    for comando in lista:
        topo = comando.upper()
        if topo.startswith(("SET NAMES", "DROP SCHEMA", "CREATE SCHEMA", "USE ", "SHOW", "CREATE INDEX")):
            continue
        if topo.startswith("ALTER TABLE"):
            if "ADD COLUMN" not in topo:
                continue  # FK, UNIQUE, CHECK e MODIFY
            comando = re.sub(r"\s+AFTER\s+\w+", "", comando)
        if topo.startswith("CREATE TABLE"):
            comando = re.sub(r"ENUM\([^)]*\)", "TEXT", comando)
            comando = comando.replace("INT PRIMARY KEY NOT NULL AUTO_INCREMENT",
                                      "INTEGER PRIMARY KEY AUTOINCREMENT")
        if topo.startswith("SELECT"):
            cursor = banco.execute(comando)
            consultas.append((comando, [d[0] for d in cursor.description], cursor.fetchall()))
            continue
        banco.execute(comando)
    tabelas = [t for (t,) in banco.execute(
        "SELECT name FROM sqlite_master WHERE type = 'table' AND name <> 'sqlite_sequence' ORDER BY name")]
    contagens = [(t, banco.execute(f"SELECT COUNT(*) FROM {t}").fetchone()[0]) for t in tabelas]
    return contagens, consultas


def valor(coluna, dado):
    if dado is None:
        return "–"
    if coluna.startswith(("valor", "total")):
        return f"{float(dado):.2f}".replace(".", ",")
    if isinstance(dado, float):
        return f"{dado:g}".replace(".", ",")
    return html.escape(str(dado))


def tabela_contagens(contagens):
    metade = (len(contagens) + 1) // 2
    linhas = []
    for i in range(metade):
        direita = contagens[i + metade] if i + metade < len(contagens) else ("", "")
        linhas.append(f"<tr><td><code>{contagens[i][0]}</code></td><td>{contagens[i][1]}</td>"
                      f"<td class=\"esq\"><code>{direita[0]}</code></td><td>{direita[1]}</td></tr>")
    return ("<table><caption>Tabela 5. Registros em cada tabela ao final do script</caption>"
            "<thead><tr><th>Tabela</th><th>Registros</th><th class=\"esq\">Tabela</th><th>Registros</th>"
            "</tr></thead><tbody>" + "".join(linhas) + "</tbody></table>")


def consulta(numero, comando, colunas, linhas):
    """Comando SQL seguido da tabela com o resultado."""
    cabecalho = "".join(f"<th>{c}</th>" for c in colunas)
    corpo = "".join("<tr>" + "".join(f"<td>{valor(c, d)}</td>" for c, d in zip(colunas, linha)) + "</tr>"
                    for linha in linhas)
    tabela = PRIMEIRA_TABELA_CONSULTA + numero - 1
    total = f"{len(linhas)} linha" + ("" if len(linhas) == 1 else "s")
    # resultados curtos ficam inteiros na página do comando; os longos podem continuar na próxima
    classe = "consulta" if len(linhas) <= 10 else "consulta longa"
    return (f"<div class=\"{classe}\"><pre>{html.escape(comando)};</pre>"
            f"<table class=\"resultado\"><caption>Tabela {tabela}. {TITULOS[numero - 1]} "
            f"({total})</caption><thead><tr>{cabecalho}</tr></thead>"
            f"<tbody>{corpo}</tbody></table></div>")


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
    for modelo in ("Conceitual", "Logico"):
        shutil.copy(os.path.join(TRABALHO, f"Trabalho_Eventos_{modelo}.png"),
                    os.path.join(FIGURAS, f"modelo_{modelo.lower()}.png"))

    contagens, consultas = executar()
    if len(consultas) != len(TITULOS):
        sys.exit(f"O script tem {len(consultas)} consultas, mas há {len(TITULOS)} títulos.")
    trechos = {"tabela_contagens": tabela_contagens(contagens)}
    for numero, (comando, colunas, linhas) in enumerate(consultas, 1):
        trechos[f"consulta_{numero}"] = consulta(numero, comando, colunas, linhas)

    with open(os.path.join(AQUI, "modelo.html"), encoding="utf-8") as arquivo:
        texto = arquivo.read()
    for chave, trecho in trechos.items():
        texto = texto.replace("{{" + chave + "}}", trecho)
    if "{{" in texto:
        sys.exit("Sobrou marcador sem substituir: " + re.search(r"\{\{\w+\}\}", texto).group())
    saida = os.path.join(AQUI, "relatorio.html")
    with open(saida, "w", encoding="utf-8") as arquivo:
        arquivo.write(texto)

    pdf = os.path.join(AQUI, "relatorio.pdf")
    if os.path.exists(pdf):
        os.remove(pdf)  # evita dar como gerado um PDF antigo
    subprocess.run([navegador(), "--headless", "--disable-gpu", "--no-pdf-header-footer",
                    f"--print-to-pdf={pdf}", "file:///" + saida.replace("\\", "/")],
                   check=True, capture_output=True, timeout=120)
    if not os.path.exists(pdf):
        sys.exit("O navegador não gerou o PDF.")
    print(f"{pdf}: {pymupdf.open(pdf).page_count} páginas")


if __name__ == "__main__":
    main()
