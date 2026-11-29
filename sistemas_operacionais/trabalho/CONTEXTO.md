# Contexto do trabalho de SO (para continuar em outro chat)

Situação em 29/11/2026. Caminhos relativos a `sistemas_operacionais/trabalho/`.
Este arquivo é só de apoio: **não incluir no .zip da entrega**.

## O pedido (`Especificação Trabalho.pdf`)
- Simulador de escalonador (C/C++, Java, JS ou Python), em dupla. Uma CPU, sem custo de troca de
  contexto, quantum em ciclos, mínimo de 2 algoritmos (1 preemptivo).
- Entrada: `<CI>: <TCPU1>, <TES1>, ..., <TCPUN>`, um processo por linha.
- Entrega: código, relatório (artigo SBC, até 6 páginas) e `README.TXT`, em
  `Aluno1_RAXXXXXX_Aluno2_RAXXXXXX.zip`. Há apresentação com o professor (Nilton Luiz Queiroz Junior).
- Seções do relatório: Resumo, Introdução, Referencial teórico, Desenvolvimento, Ambiente
  experimental, Resultados (vazão e tempo de resposta, com possíveis motivos), Conclusões.

## Preferências que pedi
- Relatório simples, sem abstract em inglês, sem gráficos complexos, sem "cara de IA".
- Cabeçalho como o da especificação, com as logos da UEM e do DIN.
- Python simples, "na unha", sem recursos avançados da linguagem.

## Feito

### `simulador/` (Python, só biblioteca padrão)
- `processo.py` (classe `Processo` e leitura), `escalonadores.py` (funções `escolher` e
  `deve_preemptar`; FCFS, RR, SRTN), `simulador.py` (`simular(processos, algoritmo, quantum)`,
  devolve dicionário), `metricas.py`, `main.py`, `gerar_entradas.py`, `experimentos.py`,
  `testes.py` (funções com `assert`), `README.TXT`, `entradas/`, `resultados/medias.csv`.
- Uso: `python main.py <entrada> <fcfs|rr|srtn> [quantum] [-v]`
- Convenções: E/S em paralelo; na fila entram chegadas, depois volta da E/S, depois preemptado
  (empate pela ordem do arquivo); SRTN usa o restante do surto atual e não preempta em empate.
- Cargas: cenários cpu (CPU 20-60, E/S 1-10), io (CPU 1-5, E/S 10-40) e misto (metade de cada);
  10 arquivos de 50 processos; 3 a 8 surtos; chegada a cada 0-10 ciclos; sementes fixas.
- Testes passaram após a última reescrita; 279 simulações idênticas às da versão anterior.

### `relatorio/`
- `modelo.html` (texto, editar aqui) → `python gerar_relatorio.py` → `relatorio.html` e
  `relatorio.pdf` (5 páginas). Precisa de matplotlib, PyMuPDF e Chrome ou Edge (não há LaTeX
  nem Word nesta máquina; o layout SBC é uma aproximação em HTML).
- Conteúdo: Tabela 1 (faixas dos surtos), Tabela 2 (vazão, resposta, retorno), 2 gráficos de
  barras, quanta 1, 4, 16 e 64, referência Tanenbaum (3ª ed., 2010).
- Os números citados no texto são digitados à mão: revisar se as cargas mudarem.

## Resultados principais (tempos em ciclos)
| Cenário | Métrica | FCFS | RR q=1 | SRTN |
|---|---|---|---|---|
| cpu | resposta / retorno | 965 / 8528 | 24 / 8924 | 2391 / 6708 |
| io | resposta / retorno | 48 / 498 | 16 / 508 | 68 / 417 |
| misto | resposta / retorno | 506 / 4342 | 21 / 2676 | 731 / 1879 |

Vazão quase igual entre algoritmos. Trocas de contexto no cpu: 11145 (RR q=1) contra 280 (FCFS).

## Falta
- [ ] Preencher nomes, RAs e e-mails (campos amarelos em `modelo.html`) e gerar o PDF de novo.
- [ ] Revisão do texto pela dupla; conferir a edição do Tanenbaum.
- [ ] Verificar se o professor exige o template oficial da SBC.
- [ ] Montar o .zip (sem `__pycache__`, sem este arquivo e sem `explicacao_simples.pdf`, que é só
  material de estudo para a apresentação).
- [ ] Commit: `simulador/`, `relatorio/` e este arquivo ainda não foram commitados.
