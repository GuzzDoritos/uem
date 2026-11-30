# Trabalho Final — Banco de Dados I

## 1. Enunciado (resumo de `trabalho_final_banco_de_dados.pdf`)

O grupo escolhe um dos 10 contextos (pelo último dígito do RA do primeiro aluno da chamada) e entrega uma solução completa de banco de dados relacional, mostrando a evolução **conceitual → lógico → físico** e comandos SQL de criação, alteração e manipulação. Pode-se acrescentar atributos/entidades, desde que **justificados**.

### Itens obrigatórios

| # | Item | Exigência |
|---|------|-----------|
| 1 | Modelo Conceitual | Entidades, relacionamentos, cardinalidades, regras de negócio |
| 2 | Modelo Lógico | Tabelas, atributos, PKs e FKs |
| 3 | Modelo Físico | Tipos de dados, restrições, **índices** e demais aspectos de implementação |
| 4 | DDL – CREATE | Todas as tabelas do cenário |
| 5 | DDL – ALTER | `ALTER TABLE` em ≥ 2 tabelas, **com justificativa** |
| 6 | DDL – DROP | `DROP TABLE` de uma tabela criada para teste |
| 7 | DML – INSERT | **≥ 15 registros por tabela** |
| 8 | DML – UPDATE/DELETE | 4 `UPDATE` e 5 `DELETE` em registros específicos |
| 9 | DQL – simples | ≥ 3 consultas com `SELECT`, `WHERE`, `ORDER BY` |
| 10 | DQL – JOIN | ≥ 3 consultas com `INNER JOIN` ou `LEFT JOIN` (2+ tabelas) |

## 2. Contexto escolhido: **Contexto 6 — Gestão de Eventos Acadêmicos e Inscrições**

Uma IES realiza semanas de curso, congressos, palestras, minicursos, oficinas, mesas-redondas e apresentações de trabalhos. Hoje usa formulários, listas de presença manuais e planilhas de certificados.

**O sistema deve:**
- Cadastrar eventos, **edições**, períodos, local, comissão organizadora, atividades, palestrantes, carga horária e público-alvo.
- Permitir inscrição em várias atividades de um mesmo evento; atividades podem ter **limite de vagas, pré-requisitos, pagamento e controle de presença**.
- Registrar inscrições, pagamentos, presença, cancelamentos e **certificados**.
- Diferenciar participantes **internos e externos**; uma pessoa pode ter **papéis diferentes** (palestrante, avaliador, organizador, monitor) em eventos distintos.
- Registrar **submissões de trabalhos** (título, autores, orientador, resumo, área temática, status, parecer dos avaliadores); um trabalho pode ter vários autores.
- Relatórios: listas de presença, inscritos por atividade, certificados com carga horária correta, pagamentos e **estatísticas de participação por curso**.

## 3. Estado atual dos arquivos

| Arquivo | Conteúdo |
|---------|----------|
| `Trabalho_Eventos.brM3` | brModelo 3 — diagrama conceitual corrigido na Fase 4 |
| `Trabalho_Eventos_Logico.brM3` | brModelo 3 — diagrama lógico gerado a partir do esquema do SQL |
| `Trabalho_Eventos_Conceitual.png`, `Trabalho_Eventos_Logico.png` | Imagens dos dois modelos |
| `Trabalho_Eventos.original.brM3` | Cópia do conceitual antes da Fase 4 (não entregar) |
| `Trabalho_Eventos.sql` | Script MySQL completo e reexecutável: schema `eventos_academicos`, com restrições e índices |

### 3.1 Tabelas (24) no `Trabalho_Eventos.sql`

- **Catálogos:** `curso`, `tipo_evento`, `local_evento`, `papel`, `tipo_atividade`, `forma_pagamento`, `area_tematica`
- **Pessoa:** `pessoa` (interno → matrícula/vínculo/curso; externo → instituição de origem)
- **Evento:** `evento`, `edicao_evento`, `pessoa_papel_edicao` (ternário pessoa × edição × papel)
- **Atividades:** `atividade`, `sessao_atividade`, `atividade_pre_requisito` (autorrelacionamento), `atividade_responsavel` (palestrante/instrutor/monitor…)
- **Inscrição:** `inscricao`, `presenca` (inscrição × sessão), `cancelamento` (0..1), `pagamento` (0..1)
- **Certificado:** `certificado` (por atividade **ou** por edição)
- **Trabalhos:** `trabalho_academico`, `trabalho_palavra_chave` (multivalorado), `trabalho_autor`, `avaliacao_trabalho`

### 3.2 Checklist do enunciado × script

| Item | Situação | Observação |
|------|----------|------------|
| Modelo Conceitual | ✅ | Alinhado ao SQL na Fase 4, cardinalidades na convenção de Heuser |
| Modelo Lógico | ✅ | 24 tabelas, 132 colunas, 24 PK, 23 UNIQUE, 35 FK |
| Modelo Físico | ✅ | Tipos, PK, FK, UNIQUE (inclusive compostos), ENUM, DEFAULT, CHECK e índices (validado no MySQL 8.4.10) |
| DDL CREATE | ✅ | 24 tabelas + FKs via `ALTER TABLE ... ADD CONSTRAINT` |
| DDL ALTER (≥2, justificado) | ✅ | `pessoa ADD data_nascimento`; `cancelamento MODIFY motivo` |
| DDL DROP | ✅ | `teste_importacao` criada e removida |
| INSERT ≥ 15/tabela | ✅ | Todas com ≥ 15 (mesmo após os DELETEs) |
| 4 UPDATE | ✅ | 4 |
| 5 DELETE | ✅ | 5 |
| 3 consultas simples | ✅ | 3 |
| 3 consultas com JOIN | ✅ | 3 com `LEFT JOIN` + 4 relatórios com `INNER JOIN` |

## 4. O que está faltando

### 4.1 Obrigatório
1. ~~**Modelo Lógico**~~ — feito na Fase 4.
2. ~~**Índices no modelo físico**~~ — feito na Fase 1 ("3ª PARTE" do script).
3. **Documento de entrega** — relatório (PDF/DOCX) com: contexto, regras de negócio, imagens do conceitual e do lógico, decisões de modelagem justificadas (entidades/atributos acrescentados), e o script comentado.

### 4.2 Inconsistências entre conceitual (`.brM3`) e SQL — resolvidas na Fase 4
- `atividade_responsavel.funcao` não aparece no conceitual — o relacionamento "Atua na atividade" (pessoa × atividade) precisa existir com o atributo `funcao`.
- `presenca.hora_entrada` / `hora_saida` não aparecem no relacionamento "Registra" (inscrição × sessão).
- Autorrelacionamento de pré-requisito está com nome padrão **"Auto Rel._1"** → renomear para **"Exige"**.
- Atributo multivalorado nomeado `palavras_chave (1, n)` → deixar `palavras_chave` com cardinalidade (1,n).
- `data_nascimento` entra via `ALTER` (ok não estar no conceitual original, mas citar no relatório).

### 4.3 Regras de negócio garantidas no banco (feito na Fase 1)
- **Duplicidade** (problema citado no próprio contexto): faltam `UNIQUE` compostos em
  `inscricao(id_pessoa, id_atividade)`, `presenca(id_inscricao, id_sessao)`,
  `pessoa_papel_edicao(id_pessoa, id_edicao, id_papel)`, `trabalho_autor(id_trabalho, id_pessoa)`,
  `avaliacao_trabalho(id_trabalho, id_avaliador)`, `edicao_evento(id_evento, numero_edicao)`,
  `atividade_pre_requisito(id_atividade, id_atividade_requisito)`, `trabalho_palavra_chave(id_trabalho, palavra_chave)`.
- **CHECKs** (MySQL ≥ 8.0.16): `data_fim >= data_inicio`, `data_hora_fim > data_hora_inicio`, `vagas > 0`, `carga_horaria > 0`, `nota BETWEEN 0 AND 10`, `id_atividade <> id_atividade_requisito`, certificado com **exatamente um** de `id_atividade`/`id_edicao`, interno com `matricula` / externo com `instituicao_origem`.

### 4.4 Qualidade / extras (opcional)
- ~~Script não é reexecutável~~ — feito (`DROP SCHEMA IF EXISTS` no topo).
- ~~Validar o script num MySQL real~~ — feito na Fase 2 (MySQL 8.4.10).
- ~~Consultas de relatório pedidas pelo contexto~~ — feito na Fase 3: inscritos por atividade, participação por curso, total pago/pendente por edição e carga horária total por pessoa (todas com `INNER JOIN` + `GROUP BY`).

## 5. Plano de implementação

**Fase 1 — Modelo físico (SQL)** ✅ concluída

> Conferida só por uma aproximação em SQLite (sem MySQL na máquina): 0 erros, sem violação de FK, todas as tabelas com ≥ 15 registros, restrições testadas com dados inválidos. As presenças e palavras-chave "duplicadas" usadas nos `DELETE` viraram "lançada por engano" e "redundante", pois os novos `UNIQUE` rejeitariam duplicatas exatas.

1. Topo do script: `DROP SCHEMA IF EXISTS eventos_academicos;` antes do `CREATE SCHEMA`.
2. Nova seção "3ª PARTE – RESTRIÇÕES E ÍNDICES" logo após as FKs:
   - `ALTER TABLE ... ADD CONSTRAINT uq_... UNIQUE (...)` para os 8 compostos de 4.3.
   - `ALTER TABLE ... ADD CONSTRAINT chk_... CHECK (...)` para as regras de 4.3.
   - `CREATE INDEX` para colunas de busca/relatório: `pessoa(nome)`, `atividade(id_edicao, status_atividade)`, `inscricao(status_inscricao)`, `pagamento(status_pagamento, data_vencimento)`, `sessao_atividade(data_hora_inicio)`, `trabalho_academico(status_avaliacao)` — com um comentário de justificativa ligando cada índice a uma consulta.
3. Conferir se os INSERTs existentes respeitam as novas restrições (ex.: nenhuma inscrição duplicada, todo certificado com XOR).

**Fase 2 — Validação** ✅ concluída

> MySQL 8.4.10 (portátil, `sql_mode` padrão): script executado duas vezes sem erros; 24 tabelas com ≥ 15 registros; 24 PK, 35 FK, 23 UNIQUE, 10 CHECK e os 6 índices criados; 20 comandos inválidos rejeitados pelos CHECKs e UNIQUEs compostos. Nenhuma correção foi necessária no script.

> Revalidado em 30/11/2026 (MySQL 8.4.10 portátil em `C:\tools\mysql`, porta 3399): sem erros nem avisos, reexecutável; as 10 consultas dão o mesmo resultado das tabelas do relatório; 21 comandos inválidos rejeitados (8 UNIQUE, 11 CHECK, 2 FK) e 1 válido aceito. Corrigido: sem `--default-character-set=utf8mb4`, o cliente do Windows (cp850) gravava os acentos corrompidos; o script agora começa com `SET NAMES utf8mb4;`.

4. Rodar o script completo num MySQL 8 (Workbench ou `docker run mysql:8`) do zero; corrigir erros de FK/CHECK.
5. Conferir contagens finais (`SELECT COUNT(*)` por tabela ≥ 15) e o resultado de cada SELECT.

**Fase 3 — Consultas extras (opcional, agrega nota)** ✅ concluída

> 4 consultas na seção "DQL - RELATÓRIOS" no fim do script; retornam 5, 6, 2 e 10 linhas na aproximação em SQLite (mesmo resultado no MySQL 8.4.10).

6. Adicionar 2–3 consultas de relatório com `INNER JOIN` + `GROUP BY` (inscritos por atividade, participação por curso, faturamento por edição).

**Fase 4 — Modelos no brModelo** ✅ concluída (falta revisão visual no brModelo)

> Feito por programa, usando as classes do brModelo 3.31. Conceitual: "Auto Rel._1" → "Exige"; atributos `funcao` (Atua) e `hora_entrada`/`hora_saida` (Registra); cardinalidades corrigidas no lado de Atividade em "Exige" (0,1)→(0,n), "Atua" (1,1)→(0,n) e "Contem" (0,n)→(1,1); rótulos sobrepostos reposicionados. `palavras_chave` já era multivalorado (1,n). Lógico: montado a partir do `information_schema` (não pelo conversor do brModelo); CHECKs e índices pertencem ao modelo físico e não aparecem nele.
>
> **Cardinalidades:** invertidas para a convenção de Heuser (a mesma do lógico): `(1,1)` ao lado de Atividade em "Recebe" = cada inscrição tem uma atividade. As cardinalidades citadas no parágrafo acima são anteriores à inversão. No ternário "Atua" (pessoa × edição × papel) todas seguem (0,n).

7. Corrigir o conceitual (itens de 4.2) e exportar PNG.
8. Converter para lógico, alinhar com o SQL final, salvar `.brM3` e exportar PNG.

**Fase 5 — Documento final** ✅ concluída (faltam nomes, RAs e professor, marcados em amarelo)

> `relatorio/`: texto em `modelo.html`, montado por `python gerar_relatorio.py` (mesmo formato do relatório de SO: modelo SBC, HTML → PDF pelo Chrome). As tabelas de resultado das consultas e a contagem de registros são geradas executando o script numa adaptação para SQLite; as figuras dos modelos ficam em páginas em paisagem.

9. Relatório com: capa, contexto e regras de negócio, conceitual, lógico, dicionário de dados resumido, justificativas (ALTERs, entidades acrescentadas, índices, CHECKs), script SQL por seção e prints dos resultados das consultas.
