-- TRABALHO FINAL - BANCO DE DADOS I
-- Contexto 6 - Sistema de Gestão de Eventos Acadêmicos e Inscrições

-- garante que os acentos sejam gravados corretamente mesmo no cliente de linha de comando do Windows
SET NAMES utf8mb4;

-- ATENÇÃO: apaga o schema anterior (se existir) para o script poder ser executado novamente do zero.
DROP SCHEMA IF EXISTS eventos_academicos;
CREATE SCHEMA eventos_academicos;
USE eventos_academicos;


-- 1ª PARTE - CRIAÇÃO DAS TABELAS

-- ---------- Tabelas de cadastro (catálogos) ----------

CREATE TABLE curso(
    id_curso INT PRIMARY KEY NOT NULL AUTO_INCREMENT,
    nome_curso VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE tipo_evento(
    id_tipo_evento INT PRIMARY KEY NOT NULL AUTO_INCREMENT,
    nome_tipo_evento VARCHAR(60) NOT NULL UNIQUE
);

CREATE TABLE local_evento(
    id_local INT PRIMARY KEY NOT NULL AUTO_INCREMENT,
    nome_local VARCHAR(100) NOT NULL UNIQUE,
    tipo_local VARCHAR(30) NOT NULL,
    endereco VARCHAR(200) NULL,
    capacidade INT NOT NULL
);

CREATE TABLE papel(
    id_papel INT PRIMARY KEY NOT NULL AUTO_INCREMENT,
    nome_papel VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE tipo_atividade(
    id_tipo_atividade INT PRIMARY KEY NOT NULL AUTO_INCREMENT,
    nome_tipo VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE forma_pagamento(
    id_forma_pagamento INT PRIMARY KEY NOT NULL AUTO_INCREMENT,
    descricao VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE area_tematica(
    id_area INT PRIMARY KEY NOT NULL AUTO_INCREMENT,
    nome_area VARCHAR(100) NOT NULL UNIQUE
);

-- ---------- Pessoa ----------
-- interno: preenche matricula, categoria_vinculo e id_curso
-- externo: preenche instituicao_origem

CREATE TABLE pessoa(
    id_pessoa INT PRIMARY KEY NOT NULL AUTO_INCREMENT,
    nome VARCHAR(120) NOT NULL,
    cpf VARCHAR(14) NOT NULL UNIQUE,
    email VARCHAR(80) NOT NULL UNIQUE,
    telefone VARCHAR(15) NULL,
    tipo_participante ENUM('Interno', 'Externo') NOT NULL,
    matricula VARCHAR(20) NULL UNIQUE,
    categoria_vinculo ENUM('Aluno', 'Docente', 'Servidor') NULL,
    instituicao_origem VARCHAR(120) NULL,
    id_curso INT NULL
);

-- ---------- Evento e edição ----------

CREATE TABLE evento(
    id_evento INT PRIMARY KEY NOT NULL AUTO_INCREMENT,
    id_tipo_evento INT NOT NULL,
    id_curso INT NULL,
    nome_evento VARCHAR(120) NOT NULL UNIQUE,
    sigla VARCHAR(20) NULL,
    descricao TEXT NULL
);

CREATE TABLE edicao_evento(
    id_edicao INT PRIMARY KEY NOT NULL AUTO_INCREMENT,
    id_evento INT NOT NULL,
    id_local INT NOT NULL,
    numero_edicao INT NOT NULL,
    tema VARCHAR(150) NULL,
    data_inicio DATE NOT NULL,
    data_fim DATE NOT NULL,
    data_abertura_inscricoes DATE NOT NULL,
    data_encerramento_inscricoes DATE NOT NULL,
    data_limite_submissao DATE NULL,
    publico_alvo VARCHAR(150) NULL,
    status_edicao ENUM('Planejada', 'Inscrições abertas', 'Em andamento', 'Encerrada', 'Cancelada') DEFAULT 'Planejada'
);

-- relacionamento ternário "Atua como" (pessoa x edição x papel)
CREATE TABLE pessoa_papel_edicao(
    id_pessoa_papel INT PRIMARY KEY NOT NULL AUTO_INCREMENT,
    id_pessoa INT NOT NULL,
    id_edicao INT NOT NULL,
    id_papel INT NOT NULL
);

-- ---------- Atividade e sessões ----------

CREATE TABLE atividade(
    id_atividade INT PRIMARY KEY NOT NULL AUTO_INCREMENT,
    id_edicao INT NOT NULL,
    id_tipo_atividade INT NOT NULL,
    titulo VARCHAR(150) NOT NULL,
    descricao TEXT NULL,
    modalidade ENUM('Presencial', 'Online', 'Híbrida') DEFAULT 'Presencial',
    carga_horaria DECIMAL(4,1) NOT NULL,
    vagas INT NULL,
    valor_interno DECIMAL(8,2) NOT NULL DEFAULT 0,
    valor_externo DECIMAL(8,2) NOT NULL DEFAULT 0,
    frequencia_minima DECIMAL(5,2) NOT NULL DEFAULT 75,
    controla_presenca BOOLEAN NOT NULL DEFAULT TRUE,
    status_atividade ENUM('Ativa', 'Cancelada', 'Encerrada') DEFAULT 'Ativa'
);

CREATE TABLE sessao_atividade(
    id_sessao INT PRIMARY KEY NOT NULL AUTO_INCREMENT,
    id_atividade INT NOT NULL,
    id_local INT NOT NULL,
    data_hora_inicio DATETIME NOT NULL,
    data_hora_fim DATETIME NOT NULL
);

-- autorrelacionamento "Exige" (atividade x atividade)
CREATE TABLE atividade_pre_requisito(
    id_pre_requisito INT PRIMARY KEY NOT NULL AUTO_INCREMENT,
    id_atividade INT NOT NULL,
    id_atividade_requisito INT NOT NULL
);

-- relacionamento "Atua na atividade" (pessoa x atividade)
CREATE TABLE atividade_responsavel(
    id_responsavel INT PRIMARY KEY NOT NULL AUTO_INCREMENT,
    id_atividade INT NOT NULL,
    id_pessoa INT NOT NULL,
    funcao ENUM('Palestrante', 'Instrutor', 'Mediador', 'Debatedor', 'Monitor') NOT NULL
);

-- ---------- Inscrição, presença, cancelamento e pagamento ----------

CREATE TABLE inscricao(
    id_inscricao INT PRIMARY KEY NOT NULL AUTO_INCREMENT,
    id_pessoa INT NOT NULL,
    id_atividade INT NOT NULL,
    data_inscricao DATETIME NOT NULL,
    status_inscricao ENUM('Pendente', 'Confirmada', 'Lista de espera', 'Cancelada') DEFAULT 'Pendente'
);

-- relacionamento "Registra presença" (inscrição x sessão)
CREATE TABLE presenca(
    id_presenca INT PRIMARY KEY NOT NULL AUTO_INCREMENT,
    id_inscricao INT NOT NULL,
    id_sessao INT NOT NULL,
    hora_entrada TIME NOT NULL,
    hora_saida TIME NULL
);

-- id_inscricao UNIQUE: no máximo um cancelamento por inscrição
CREATE TABLE cancelamento(
    id_cancelamento INT PRIMARY KEY NOT NULL AUTO_INCREMENT,
    id_inscricao INT NOT NULL UNIQUE,
    data_cancelamento DATETIME NOT NULL,
    motivo VARCHAR(200) NOT NULL,
    origem_cancelamento ENUM('Participante', 'Organização') NOT NULL
);

-- id_inscricao UNIQUE: no máximo um pagamento por inscrição
CREATE TABLE pagamento(
    id_pagamento INT PRIMARY KEY NOT NULL AUTO_INCREMENT,
    id_inscricao INT NOT NULL UNIQUE,
    id_forma_pagamento INT NOT NULL,
    valor DECIMAL(8,2) NOT NULL,
    data_vencimento DATE NOT NULL,
    data_pagamento DATETIME NULL,
    status_pagamento ENUM('Pendente', 'Pago', 'Estornado', 'Cancelado') DEFAULT 'Pendente',
    codigo_transacao VARCHAR(60) NULL UNIQUE
);

-- ---------- Certificado ----------
-- preencher id_atividade OU id_edicao (nunca os dois)

CREATE TABLE certificado(
    id_certificado INT PRIMARY KEY NOT NULL AUTO_INCREMENT,
    id_pessoa INT NOT NULL,
    id_atividade INT NULL,
    id_edicao INT NULL,
    codigo_validacao VARCHAR(36) NOT NULL UNIQUE,
    tipo_certificado ENUM('Participação', 'Palestrante', 'Monitoria', 'Organização', 'Avaliação', 'Apresentação') NOT NULL,
    carga_horaria DECIMAL(5,1) NOT NULL,
    data_emissao DATETIME NOT NULL
);

-- ---------- Trabalhos acadêmicos ----------

CREATE TABLE trabalho_academico(
    id_trabalho INT PRIMARY KEY NOT NULL AUTO_INCREMENT,
    id_edicao INT NOT NULL,
    id_area INT NOT NULL,
    id_orientador INT NOT NULL,
    id_atividade_apresentacao INT NULL,
    titulo VARCHAR(200) NOT NULL,
    resumo TEXT NOT NULL,
    modalidade_apresentacao ENUM('Oral', 'Pôster') NOT NULL,
    arquivo_url VARCHAR(255) NULL,
    data_submissao DATETIME NOT NULL,
    status_avaliacao ENUM('Submetido', 'Em avaliação', 'Aprovado', 'Aprovado com ressalvas', 'Reprovado') DEFAULT 'Submetido'
);

-- atributo multivalorado "palavras_chave"
CREATE TABLE trabalho_palavra_chave(
    id_palavra_chave INT PRIMARY KEY NOT NULL AUTO_INCREMENT,
    id_trabalho INT NOT NULL,
    palavra_chave VARCHAR(60) NOT NULL
);

-- relacionamento "Escreve" (pessoa x trabalho)
CREATE TABLE trabalho_autor(
    id_trabalho_autor INT PRIMARY KEY NOT NULL AUTO_INCREMENT,
    id_trabalho INT NOT NULL,
    id_pessoa INT NOT NULL,
    ordem_autor TINYINT NOT NULL,
    apresentador BOOLEAN NOT NULL DEFAULT FALSE
);

-- relacionamento "Avalia" (pessoa x trabalho)
CREATE TABLE avaliacao_trabalho(
    id_avaliacao INT PRIMARY KEY NOT NULL AUTO_INCREMENT,
    id_trabalho INT NOT NULL,
    id_avaliador INT NOT NULL,
    nota DECIMAL(4,2) NULL,
    resultado ENUM('Aprovar', 'Aprovar com ressalvas', 'Reprovar') NULL,
    parecer TEXT NULL,
    data_avaliacao DATETIME NULL
);


-- 2ª PARTE - CHAVES ESTRANGEIRAS
-- ALTER TABLE tabela ADD CONSTRAINT nomeFK FOREIGN KEY (campo) REFERENCES origem (id);

-- pessoa
ALTER TABLE pessoa ADD CONSTRAINT pessoaCursoFK FOREIGN KEY (id_curso) REFERENCES curso (id_curso);

-- evento
ALTER TABLE evento ADD CONSTRAINT eventoTipoFK FOREIGN KEY (id_tipo_evento) REFERENCES tipo_evento (id_tipo_evento);
ALTER TABLE evento ADD CONSTRAINT eventoCursoFK FOREIGN KEY (id_curso) REFERENCES curso (id_curso);

-- edicao_evento
ALTER TABLE edicao_evento ADD CONSTRAINT edicaoEventoFK FOREIGN KEY (id_evento) REFERENCES evento (id_evento);
ALTER TABLE edicao_evento ADD CONSTRAINT edicaoLocalFK FOREIGN KEY (id_local) REFERENCES local_evento (id_local);

-- pessoa_papel_edicao
ALTER TABLE pessoa_papel_edicao ADD CONSTRAINT ppePessoaFK FOREIGN KEY (id_pessoa) REFERENCES pessoa (id_pessoa);
ALTER TABLE pessoa_papel_edicao ADD CONSTRAINT ppeEdicaoFK FOREIGN KEY (id_edicao) REFERENCES edicao_evento (id_edicao);
ALTER TABLE pessoa_papel_edicao ADD CONSTRAINT ppePapelFK FOREIGN KEY (id_papel) REFERENCES papel (id_papel);

-- atividade
ALTER TABLE atividade ADD CONSTRAINT atividadeEdicaoFK FOREIGN KEY (id_edicao) REFERENCES edicao_evento (id_edicao);
ALTER TABLE atividade ADD CONSTRAINT atividadeTipoFK FOREIGN KEY (id_tipo_atividade) REFERENCES tipo_atividade (id_tipo_atividade);

-- sessao_atividade
ALTER TABLE sessao_atividade ADD CONSTRAINT sessaoAtividadeFK FOREIGN KEY (id_atividade) REFERENCES atividade (id_atividade);
ALTER TABLE sessao_atividade ADD CONSTRAINT sessaoLocalFK FOREIGN KEY (id_local) REFERENCES local_evento (id_local);

-- atividade_pre_requisito
ALTER TABLE atividade_pre_requisito ADD CONSTRAINT preReqAtividadeFK FOREIGN KEY (id_atividade) REFERENCES atividade (id_atividade);
ALTER TABLE atividade_pre_requisito ADD CONSTRAINT preReqRequisitoFK FOREIGN KEY (id_atividade_requisito) REFERENCES atividade (id_atividade);

-- atividade_responsavel
ALTER TABLE atividade_responsavel ADD CONSTRAINT respAtividadeFK FOREIGN KEY (id_atividade) REFERENCES atividade (id_atividade);
ALTER TABLE atividade_responsavel ADD CONSTRAINT respPessoaFK FOREIGN KEY (id_pessoa) REFERENCES pessoa (id_pessoa);

-- inscricao
ALTER TABLE inscricao ADD CONSTRAINT inscricaoPessoaFK FOREIGN KEY (id_pessoa) REFERENCES pessoa (id_pessoa);
ALTER TABLE inscricao ADD CONSTRAINT inscricaoAtividadeFK FOREIGN KEY (id_atividade) REFERENCES atividade (id_atividade);

-- presenca
ALTER TABLE presenca ADD CONSTRAINT presencaInscricaoFK FOREIGN KEY (id_inscricao) REFERENCES inscricao (id_inscricao);
ALTER TABLE presenca ADD CONSTRAINT presencaSessaoFK FOREIGN KEY (id_sessao) REFERENCES sessao_atividade (id_sessao);

-- cancelamento
ALTER TABLE cancelamento ADD CONSTRAINT cancelamentoInscricaoFK FOREIGN KEY (id_inscricao) REFERENCES inscricao (id_inscricao);

-- pagamento
ALTER TABLE pagamento ADD CONSTRAINT pagamentoInscricaoFK FOREIGN KEY (id_inscricao) REFERENCES inscricao (id_inscricao);
ALTER TABLE pagamento ADD CONSTRAINT pagamentoFormaFK FOREIGN KEY (id_forma_pagamento) REFERENCES forma_pagamento (id_forma_pagamento);

-- certificado
ALTER TABLE certificado ADD CONSTRAINT certificadoPessoaFK FOREIGN KEY (id_pessoa) REFERENCES pessoa (id_pessoa);
ALTER TABLE certificado ADD CONSTRAINT certificadoAtividadeFK FOREIGN KEY (id_atividade) REFERENCES atividade (id_atividade);
ALTER TABLE certificado ADD CONSTRAINT certificadoEdicaoFK FOREIGN KEY (id_edicao) REFERENCES edicao_evento (id_edicao);

-- trabalho_academico
ALTER TABLE trabalho_academico ADD CONSTRAINT trabalhoEdicaoFK FOREIGN KEY (id_edicao) REFERENCES edicao_evento (id_edicao);
ALTER TABLE trabalho_academico ADD CONSTRAINT trabalhoAreaFK FOREIGN KEY (id_area) REFERENCES area_tematica (id_area);
ALTER TABLE trabalho_academico ADD CONSTRAINT trabalhoOrientadorFK FOREIGN KEY (id_orientador) REFERENCES pessoa (id_pessoa);
ALTER TABLE trabalho_academico ADD CONSTRAINT trabalhoAtividadeFK FOREIGN KEY (id_atividade_apresentacao) REFERENCES atividade (id_atividade);

-- trabalho_palavra_chave
ALTER TABLE trabalho_palavra_chave ADD CONSTRAINT palavraTrabalhoFK FOREIGN KEY (id_trabalho) REFERENCES trabalho_academico (id_trabalho);

-- trabalho_autor
ALTER TABLE trabalho_autor ADD CONSTRAINT autorTrabalhoFK FOREIGN KEY (id_trabalho) REFERENCES trabalho_academico (id_trabalho);
ALTER TABLE trabalho_autor ADD CONSTRAINT autorPessoaFK FOREIGN KEY (id_pessoa) REFERENCES pessoa (id_pessoa);

-- avaliacao_trabalho
ALTER TABLE avaliacao_trabalho ADD CONSTRAINT avaliacaoTrabalhoFK FOREIGN KEY (id_trabalho) REFERENCES trabalho_academico (id_trabalho);
ALTER TABLE avaliacao_trabalho ADD CONSTRAINT avaliacaoAvaliadorFK FOREIGN KEY (id_avaliador) REFERENCES pessoa (id_pessoa);


-- 3ª PARTE - RESTRIÇÕES E ÍNDICES

-- ---------- Unicidade composta (evita registros duplicados) ----------

-- um evento não repete o número de edição
ALTER TABLE edicao_evento ADD CONSTRAINT uq_edicao_numero UNIQUE (id_evento, numero_edicao);

-- a pessoa não recebe o mesmo papel duas vezes na mesma edição (pode ter papéis diferentes)
ALTER TABLE pessoa_papel_edicao ADD CONSTRAINT uq_pessoa_edicao_papel UNIQUE (id_pessoa, id_edicao, id_papel);

-- cada pré-requisito é cadastrado uma única vez
ALTER TABLE atividade_pre_requisito ADD CONSTRAINT uq_pre_requisito UNIQUE (id_atividade, id_atividade_requisito);

-- uma inscrição por pessoa em cada atividade (quem cancelou reativa a mesma inscrição)
ALTER TABLE inscricao ADD CONSTRAINT uq_inscricao_pessoa_atividade UNIQUE (id_pessoa, id_atividade);

-- uma presença por inscrição em cada sessão
ALTER TABLE presenca ADD CONSTRAINT uq_presenca_inscricao_sessao UNIQUE (id_inscricao, id_sessao);

-- a palavra-chave não se repete no mesmo trabalho
ALTER TABLE trabalho_palavra_chave ADD CONSTRAINT uq_trabalho_palavra UNIQUE (id_trabalho, palavra_chave);

-- a pessoa aparece uma única vez como autora do trabalho
ALTER TABLE trabalho_autor ADD CONSTRAINT uq_trabalho_autor UNIQUE (id_trabalho, id_pessoa);

-- cada avaliador emite um único parecer por trabalho
ALTER TABLE avaliacao_trabalho ADD CONSTRAINT uq_avaliacao_avaliador UNIQUE (id_trabalho, id_avaliador);

-- ---------- Regras de negócio (CHECK, exige MySQL 8.0.16 ou superior) ----------

-- interno tem matrícula e vínculo; externo tem instituição de origem
ALTER TABLE pessoa ADD CONSTRAINT chk_pessoa_tipo CHECK (
    (tipo_participante = 'Interno'
        AND matricula IS NOT NULL AND categoria_vinculo IS NOT NULL AND instituicao_origem IS NULL)
    OR
    (tipo_participante = 'Externo'
        AND instituicao_origem IS NOT NULL AND matricula IS NULL AND categoria_vinculo IS NULL)
);

-- a edição e o período de inscrições não terminam antes de começar
ALTER TABLE edicao_evento ADD CONSTRAINT chk_edicao_periodo CHECK (data_fim >= data_inicio);
ALTER TABLE edicao_evento ADD CONSTRAINT chk_edicao_inscricoes CHECK (data_encerramento_inscricoes >= data_abertura_inscricoes);

-- vagas NULL significa atividade sem limite
ALTER TABLE atividade ADD CONSTRAINT chk_atividade_vagas CHECK (vagas IS NULL OR vagas > 0);
ALTER TABLE atividade ADD CONSTRAINT chk_atividade_carga CHECK (carga_horaria > 0);

ALTER TABLE sessao_atividade ADD CONSTRAINT chk_sessao_horario CHECK (data_hora_fim > data_hora_inicio);

-- uma atividade não pode ser pré-requisito dela mesma
ALTER TABLE atividade_pre_requisito ADD CONSTRAINT chk_pre_requisito_distinto CHECK (id_atividade <> id_atividade_requisito);

-- o certificado é de uma atividade OU de uma edição (exatamente um dos dois)
ALTER TABLE certificado ADD CONSTRAINT chk_certificado_origem CHECK (
    (id_atividade IS NOT NULL AND id_edicao IS NULL)
    OR
    (id_atividade IS NULL AND id_edicao IS NOT NULL)
);
ALTER TABLE certificado ADD CONSTRAINT chk_certificado_carga CHECK (carga_horaria > 0);

-- nota NULL significa avaliação ainda não realizada
ALTER TABLE avaliacao_trabalho ADD CONSTRAINT chk_avaliacao_nota CHECK (nota IS NULL OR nota BETWEEN 0 AND 10);

-- ---------- Índices para buscas e relatórios ----------
-- PK, UNIQUE e FK já criam índices; os abaixo atendem filtros e ordenações frequentes.

-- busca de participantes por nome e listas em ordem alfabética (consultas com JOIN 1 e 2)
CREATE INDEX idx_pessoa_nome ON pessoa (nome);

-- atividades de uma edição filtradas pela situação (consulta simples 1)
CREATE INDEX idx_atividade_edicao_status ON atividade (id_edicao, status_atividade);

-- relatórios de inscrições por situação (confirmadas, pendentes, lista de espera)
CREATE INDEX idx_inscricao_status ON inscricao (status_inscricao);

-- cobrança: pagamentos pendentes ordenados pelo vencimento (consulta simples 3)
CREATE INDEX idx_pagamento_status_vencimento ON pagamento (status_pagamento, data_vencimento);

-- programação por data e listas de presença do dia
CREATE INDEX idx_sessao_inicio ON sessao_atividade (data_hora_inicio);

-- acompanhamento das submissões por situação da avaliação
CREATE INDEX idx_trabalho_status ON trabalho_academico (status_avaliacao);

SHOW TABLES;

-- DDL - ALTERAÇÃO DE TABELAS (ALTER TABLE)

-- 1) pessoa: incluir a data de nascimento.
-- Justificativa: a coordenação pediu estatísticas de participação por faixa etária.
ALTER TABLE pessoa ADD COLUMN data_nascimento DATE NULL AFTER email;

-- 2) cancelamento: aumentar o campo motivo.
-- Justificativa: alguns motivos passam de 200 caracteres e estavam sendo cortados.
ALTER TABLE cancelamento MODIFY motivo VARCHAR(300) NOT NULL;


-- DDL - REMOÇÃO DE TABELA (DROP TABLE)
-- Tabela criada apenas para teste e removida em seguida.

CREATE TABLE teste_importacao(
    id_teste INT PRIMARY KEY NOT NULL AUTO_INCREMENT,
    nome VARCHAR(120) NOT NULL
);

DROP TABLE teste_importacao;

-- DML - INSERÇÃO DE DADOS (INSERT)

-- curso
INSERT INTO curso (nome_curso) VALUES ('Ciência da Computação');
INSERT INTO curso (nome_curso) VALUES ('Engenharia de Software');
INSERT INTO curso (nome_curso) VALUES ('Sistemas de Informação');
INSERT INTO curso (nome_curso) VALUES ('Engenharia Civil');
INSERT INTO curso (nome_curso) VALUES ('Engenharia Elétrica');
INSERT INTO curso (nome_curso) VALUES ('Administração');
INSERT INTO curso (nome_curso) VALUES ('Direito');
INSERT INTO curso (nome_curso) VALUES ('Medicina');
INSERT INTO curso (nome_curso) VALUES ('Enfermagem');
INSERT INTO curso (nome_curso) VALUES ('Psicologia');
INSERT INTO curso (nome_curso) VALUES ('Pedagogia');
INSERT INTO curso (nome_curso) VALUES ('Matemática');
INSERT INTO curso (nome_curso) VALUES ('Física');
INSERT INTO curso (nome_curso) VALUES ('Química');
INSERT INTO curso (nome_curso) VALUES ('Biologia');

-- tipo_evento
INSERT INTO tipo_evento (nome_tipo_evento) VALUES ('Semana de curso');
INSERT INTO tipo_evento (nome_tipo_evento) VALUES ('Congresso');
INSERT INTO tipo_evento (nome_tipo_evento) VALUES ('Simpósio');
INSERT INTO tipo_evento (nome_tipo_evento) VALUES ('Jornada acadêmica');
INSERT INTO tipo_evento (nome_tipo_evento) VALUES ('Seminário');
INSERT INTO tipo_evento (nome_tipo_evento) VALUES ('Encontro científico');
INSERT INTO tipo_evento (nome_tipo_evento) VALUES ('Workshop');
INSERT INTO tipo_evento (nome_tipo_evento) VALUES ('Fórum');
INSERT INTO tipo_evento (nome_tipo_evento) VALUES ('Colóquio');
INSERT INTO tipo_evento (nome_tipo_evento) VALUES ('Mostra científica');
INSERT INTO tipo_evento (nome_tipo_evento) VALUES ('Feira de profissões');
INSERT INTO tipo_evento (nome_tipo_evento) VALUES ('Hackathon');
INSERT INTO tipo_evento (nome_tipo_evento) VALUES ('Maratona de programação');
INSERT INTO tipo_evento (nome_tipo_evento) VALUES ('Ciclo de palestras');
INSERT INTO tipo_evento (nome_tipo_evento) VALUES ('Conferência');

-- local_evento
INSERT INTO local_evento (nome_local, tipo_local, endereco, capacidade) VALUES ('Auditório Central', 'Auditório', 'Campus Sede - Bloco Central', 400);
INSERT INTO local_evento (nome_local, tipo_local, endereco, capacidade) VALUES ('Anfiteatro do Bloco C', 'Anfiteatro', 'Campus Sede - Bloco C', 150);
INSERT INTO local_evento (nome_local, tipo_local, endereco, capacidade) VALUES ('Laboratório de Informática 1', 'Laboratório', 'Campus Sede - Bloco A', 30);
INSERT INTO local_evento (nome_local, tipo_local, endereco, capacidade) VALUES ('Laboratório de Informática 2', 'Laboratório', 'Campus Sede - Bloco A', 30);
INSERT INTO local_evento (nome_local, tipo_local, endereco, capacidade) VALUES ('Laboratório de Redes', 'Laboratório', 'Campus Sede - Bloco A', 25);
INSERT INTO local_evento (nome_local, tipo_local, endereco, capacidade) VALUES ('Sala 101 - Bloco A', 'Sala', 'Campus Sede - Bloco A', 50);
INSERT INTO local_evento (nome_local, tipo_local, endereco, capacidade) VALUES ('Sala 102 - Bloco A', 'Sala', 'Campus Sede - Bloco A', 50);
INSERT INTO local_evento (nome_local, tipo_local, endereco, capacidade) VALUES ('Sala 205 - Bloco B', 'Sala', 'Campus Sede - Bloco B', 40);
INSERT INTO local_evento (nome_local, tipo_local, endereco, capacidade) VALUES ('Sala de Reuniões da Pós-Graduação', 'Sala', 'Campus Sede - Bloco D', 20);
INSERT INTO local_evento (nome_local, tipo_local, endereco, capacidade) VALUES ('Hall do Bloco D', 'Hall', 'Campus Sede - Bloco D', 200);
INSERT INTO local_evento (nome_local, tipo_local, endereco, capacidade) VALUES ('Teatro Universitário', 'Auditório', 'Av. Colombo, 5790', 600);
INSERT INTO local_evento (nome_local, tipo_local, endereco, capacidade) VALUES ('Laboratório de Enfermagem', 'Laboratório', 'Campus Saúde - Bloco 2', 30);
INSERT INTO local_evento (nome_local, tipo_local, endereco, capacidade) VALUES ('Biblioteca Central - Sala Multiuso', 'Sala', 'Campus Sede - Biblioteca', 60);
INSERT INTO local_evento (nome_local, tipo_local, endereco, capacidade) VALUES ('Canteiro de Obras Parceiro', 'Externo', 'Av. Tuiuti, 1200', 20);
INSERT INTO local_evento (nome_local, tipo_local, endereco, capacidade) VALUES ('Sala Virtual', 'Online', NULL, 500);

-- papel
INSERT INTO papel (nome_papel) VALUES ('Organizador');
INSERT INTO papel (nome_papel) VALUES ('Coordenador geral');
INSERT INTO papel (nome_papel) VALUES ('Coordenador científico');
INSERT INTO papel (nome_papel) VALUES ('Comissão científica');
INSERT INTO papel (nome_papel) VALUES ('Avaliador');
INSERT INTO papel (nome_papel) VALUES ('Monitor geral');
INSERT INTO papel (nome_papel) VALUES ('Secretaria');
INSERT INTO papel (nome_papel) VALUES ('Tesoureiro');
INSERT INTO papel (nome_papel) VALUES ('Comunicação');
INSERT INTO papel (nome_papel) VALUES ('Credenciamento');
INSERT INTO papel (nome_papel) VALUES ('Apoio técnico');
INSERT INTO papel (nome_papel) VALUES ('Cerimonial');
INSERT INTO papel (nome_papel) VALUES ('Logística');
INSERT INTO papel (nome_papel) VALUES ('Revisor de anais');
INSERT INTO papel (nome_papel) VALUES ('Mestre de cerimônias');

-- tipo_atividade
INSERT INTO tipo_atividade (nome_tipo) VALUES ('Palestra');
INSERT INTO tipo_atividade (nome_tipo) VALUES ('Palestra de abertura');
INSERT INTO tipo_atividade (nome_tipo) VALUES ('Minicurso');
INSERT INTO tipo_atividade (nome_tipo) VALUES ('Oficina');
INSERT INTO tipo_atividade (nome_tipo) VALUES ('Mesa-redonda');
INSERT INTO tipo_atividade (nome_tipo) VALUES ('Apresentação oral');
INSERT INTO tipo_atividade (nome_tipo) VALUES ('Sessão de pôsteres');
INSERT INTO tipo_atividade (nome_tipo) VALUES ('Workshop prático');
INSERT INTO tipo_atividade (nome_tipo) VALUES ('Painel');
INSERT INTO tipo_atividade (nome_tipo) VALUES ('Conferência');
INSERT INTO tipo_atividade (nome_tipo) VALUES ('Debate');
INSERT INTO tipo_atividade (nome_tipo) VALUES ('Visita técnica');
INSERT INTO tipo_atividade (nome_tipo) VALUES ('Hackathon');
INSERT INTO tipo_atividade (nome_tipo) VALUES ('Maratona');
INSERT INTO tipo_atividade (nome_tipo) VALUES ('Roda de conversa');

-- forma_pagamento
INSERT INTO forma_pagamento (descricao) VALUES ('PIX');
INSERT INTO forma_pagamento (descricao) VALUES ('Cartão de crédito');
INSERT INTO forma_pagamento (descricao) VALUES ('Cartão de débito');
INSERT INTO forma_pagamento (descricao) VALUES ('Boleto bancário');
INSERT INTO forma_pagamento (descricao) VALUES ('Transferência TED');
INSERT INTO forma_pagamento (descricao) VALUES ('Transferência DOC');
INSERT INTO forma_pagamento (descricao) VALUES ('Dinheiro');
INSERT INTO forma_pagamento (descricao) VALUES ('Depósito bancário');
INSERT INTO forma_pagamento (descricao) VALUES ('Empenho institucional');
INSERT INTO forma_pagamento (descricao) VALUES ('Carteira digital');
INSERT INTO forma_pagamento (descricao) VALUES ('PayPal');
INSERT INTO forma_pagamento (descricao) VALUES ('Mercado Pago');
INSERT INTO forma_pagamento (descricao) VALUES ('PicPay');
INSERT INTO forma_pagamento (descricao) VALUES ('Débito em folha');
INSERT INTO forma_pagamento (descricao) VALUES ('Cheque');

-- area_tematica
INSERT INTO area_tematica (nome_area) VALUES ('Inteligência Artificial');
INSERT INTO area_tematica (nome_area) VALUES ('Banco de Dados');
INSERT INTO area_tematica (nome_area) VALUES ('Engenharia de Software');
INSERT INTO area_tematica (nome_area) VALUES ('Redes de Computadores');
INSERT INTO area_tematica (nome_area) VALUES ('Segurança da Informação');
INSERT INTO area_tematica (nome_area) VALUES ('Computação Gráfica');
INSERT INTO area_tematica (nome_area) VALUES ('Educação');
INSERT INTO area_tematica (nome_area) VALUES ('Saúde Pública');
INSERT INTO area_tematica (nome_area) VALUES ('Meio Ambiente');
INSERT INTO area_tematica (nome_area) VALUES ('Gestão e Negócios');
INSERT INTO area_tematica (nome_area) VALUES ('Direito Digital');
INSERT INTO area_tematica (nome_area) VALUES ('Robótica');
INSERT INTO area_tematica (nome_area) VALUES ('Internet das Coisas');
INSERT INTO area_tematica (nome_area) VALUES ('Ciência de Dados');
INSERT INTO area_tematica (nome_area) VALUES ('Interação Humano-Computador');

-- pessoa
INSERT INTO pessoa (nome, cpf, email, data_nascimento, telefone, tipo_participante, matricula, categoria_vinculo, instituicao_origem, id_curso) VALUES ('Carlos Eduardo Lima', '017.654.321-37', 'carlos.lima@universidade.edu.br', '1974-01-11', '(44) 98837-2271', 'Interno', 'DOC1001', 'Docente', NULL, NULL);
INSERT INTO pessoa (nome, cpf, email, data_nascimento, telefone, tipo_participante, matricula, categoria_vinculo, instituicao_origem, id_curso) VALUES ('Fernanda Souza Martins', '025.308.642-74', 'fernanda.martins@universidade.edu.br', '1976-02-12', '(44) 98874-2542', 'Interno', 'DOC1002', 'Docente', NULL, NULL);
INSERT INTO pessoa (nome, cpf, email, data_nascimento, telefone, tipo_participante, matricula, categoria_vinculo, instituicao_origem, id_curso) VALUES ('Ricardo Alves Pereira', '032.962.963-11', 'ricardo.pereira@universidade.edu.br', '1978-03-13', '(44) 98911-2813', 'Interno', 'DOC1003', 'Docente', NULL, NULL);
INSERT INTO pessoa (nome, cpf, email, data_nascimento, telefone, tipo_participante, matricula, categoria_vinculo, instituicao_origem, id_curso) VALUES ('Juliana Costa Ribeiro', '040.617.284-48', 'juliana.ribeiro@universidade.edu.br', '1980-04-14', '(44) 98948-3084', 'Interno', 'DOC1004', 'Docente', NULL, NULL);
INSERT INTO pessoa (nome, cpf, email, data_nascimento, telefone, tipo_participante, matricula, categoria_vinculo, instituicao_origem, id_curso) VALUES ('Ana Beatriz Oliveira', '048.271.605-85', 'ana.oliveira@aluno.universidade.edu.br', '2004-05-08', '(44) 98985-3355', 'Interno', 'RA120065', 'Aluno', NULL, 1);
INSERT INTO pessoa (nome, cpf, email, data_nascimento, telefone, tipo_participante, matricula, categoria_vinculo, instituicao_origem, id_curso) VALUES ('Bruno Henrique Silva', '055.925.926-22', 'bruno.silva@aluno.universidade.edu.br', '1999-06-09', '(44) 99022-3626', 'Interno', 'RA120078', 'Aluno', NULL, 1);
INSERT INTO pessoa (nome, cpf, email, data_nascimento, telefone, tipo_participante, matricula, categoria_vinculo, instituicao_origem, id_curso) VALUES ('Camila Rodrigues Alves', '063.580.247-59', 'camila.alves@aluno.universidade.edu.br', '2000-07-10', '(44) 99059-3897', 'Interno', 'RA120091', 'Aluno', NULL, 2);
INSERT INTO pessoa (nome, cpf, email, data_nascimento, telefone, tipo_participante, matricula, categoria_vinculo, instituicao_origem, id_curso) VALUES ('Diego Fernandes Costa', '071.234.568-96', 'diego.costa@aluno.universidade.edu.br', '2001-08-11', '(44) 99096-4168', 'Interno', 'RA120104', 'Aluno', NULL, 3);
INSERT INTO pessoa (nome, cpf, email, data_nascimento, telefone, tipo_participante, matricula, categoria_vinculo, instituicao_origem, id_curso) VALUES ('Eduarda Martins Souza', '078.888.889-33', 'eduarda.souza@aluno.universidade.edu.br', '2002-09-12', '(44) 99133-4439', 'Interno', 'RA120117', 'Aluno', NULL, 7);
INSERT INTO pessoa (nome, cpf, email, data_nascimento, telefone, tipo_participante, matricula, categoria_vinculo, instituicao_origem, id_curso) VALUES ('Felipe Augusto Ramos', '086.543.210-70', 'felipe.ramos@aluno.universidade.edu.br', '2003-10-13', '(44) 99170-4710', 'Interno', 'RA120130', 'Aluno', NULL, 9);
INSERT INTO pessoa (nome, cpf, email, data_nascimento, telefone, tipo_participante, matricula, categoria_vinculo, instituicao_origem, id_curso) VALUES ('Gabriela Nogueira Pires', '094.197.531-07', 'gabriela.pires@aluno.universidade.edu.br', '2004-11-14', '(44) 99207-4981', 'Interno', 'RA120143', 'Aluno', NULL, 11);
INSERT INTO pessoa (nome, cpf, email, data_nascimento, telefone, tipo_participante, matricula, categoria_vinculo, instituicao_origem, id_curso) VALUES ('Márcia Helena Dias', '011.851.853-44', 'marcia.dias@universidade.edu.br', '1984-03-12', '(44) 99244-5252', 'Interno', 'SRV512', 'Servidor', NULL, NULL);
INSERT INTO pessoa (nome, cpf, email, data_nascimento, telefone, tipo_participante, matricula, categoria_vinculo, instituicao_origem, id_curso) VALUES ('Rodrigo Tavares Lemos', '019.506.174-81', 'rodrigo.lemos@gmail.com', '1988-03-15', '(44) 99281-5523', 'Externo', NULL, NULL, 'UTFPR', NULL);
INSERT INTO pessoa (nome, cpf, email, data_nascimento, telefone, tipo_participante, matricula, categoria_vinculo, instituicao_origem, id_curso) VALUES ('Beatriz Fontana Klein', '027.160.495-18', 'beatriz.klein@gmail.com', '1989-04-15', '(44) 99318-5794', 'Externo', NULL, NULL, 'UFPR', NULL);
INSERT INTO pessoa (nome, cpf, email, data_nascimento, telefone, tipo_participante, matricula, categoria_vinculo, instituicao_origem, id_curso) VALUES ('Amanda Coutinho Reis', '034.814.816-55', 'amanda.reis@gmail.com', '1990-05-15', '(44) 99355-6065', 'Externo', NULL, NULL, 'USP', NULL);

-- evento
INSERT INTO evento (id_tipo_evento, id_curso, nome_evento, sigla, descricao) VALUES (1, 1, 'Semana da Computação', 'SECOMP', 'Semana acadêmica do curso de Ciência da Computação.');
INSERT INTO evento (id_tipo_evento, id_curso, nome_evento, sigla, descricao) VALUES (1, 2, 'Semana de Engenharia de Software', 'SEMESW', 'Semana acadêmica do curso de Engenharia de Software.');
INSERT INTO evento (id_tipo_evento, id_curso, nome_evento, sigla, descricao) VALUES (1, 3, 'Semana Acadêmica de Sistemas de Informação', 'SEMASI', 'Semana acadêmica do curso de Sistemas de Informação.');
INSERT INTO evento (id_tipo_evento, id_curso, nome_evento, sigla, descricao) VALUES (1, 4, 'Semana da Engenharia Civil', 'SEMCIVIL', 'Semana acadêmica do curso de Engenharia Civil.');
INSERT INTO evento (id_tipo_evento, id_curso, nome_evento, sigla, descricao) VALUES (1, 7, 'Semana Jurídica', 'SEMJUR', 'Semana acadêmica do curso de Direito.');
INSERT INTO evento (id_tipo_evento, id_curso, nome_evento, sigla, descricao) VALUES (2, NULL, 'Congresso de Iniciação Científica', 'CIC', 'Congresso anual de iniciação científica da instituição.');
INSERT INTO evento (id_tipo_evento, id_curso, nome_evento, sigla, descricao) VALUES (3, NULL, 'Simpósio de Inteligência Artificial', 'SIMIA', 'Simpósio sobre pesquisa e aplicações de IA.');
INSERT INTO evento (id_tipo_evento, id_curso, nome_evento, sigla, descricao) VALUES (4, 9, 'Jornada de Enfermagem', 'JENF', 'Jornada acadêmica do curso de Enfermagem.');
INSERT INTO evento (id_tipo_evento, id_curso, nome_evento, sigla, descricao) VALUES (5, 11, 'Seminário de Educação', 'SEMED', 'Seminário sobre práticas pedagógicas.');
INSERT INTO evento (id_tipo_evento, id_curso, nome_evento, sigla, descricao) VALUES (6, NULL, 'Encontro de Tecnologia e Inovação', 'ETI', 'Encontro entre universidade e empresas de tecnologia.');
INSERT INTO evento (id_tipo_evento, id_curso, nome_evento, sigla, descricao) VALUES (7, NULL, 'Workshop de Segurança da Informação', 'WSI', 'Workshop prático de segurança da informação.');
INSERT INTO evento (id_tipo_evento, id_curso, nome_evento, sigla, descricao) VALUES (8, NULL, 'Fórum de Saúde Pública', 'FSP', 'Fórum de debates sobre saúde pública.');
INSERT INTO evento (id_tipo_evento, id_curso, nome_evento, sigla, descricao) VALUES (10, NULL, 'Mostra Científica', 'MOSTRA', 'Mostra de trabalhos científicos de graduação.');
INSERT INTO evento (id_tipo_evento, id_curso, nome_evento, sigla, descricao) VALUES (12, NULL, 'Hackathon Acadêmico', 'HACKA', 'Maratona de desenvolvimento de soluções.');
INSERT INTO evento (id_tipo_evento, id_curso, nome_evento, sigla, descricao) VALUES (13, 1, 'Maratona de Programação', 'MARATONA', 'Seletiva local da maratona de programação.');

-- edicao_evento
INSERT INTO edicao_evento (id_evento, id_local, numero_edicao, tema, data_inicio, data_fim, data_abertura_inscricoes, data_encerramento_inscricoes, data_limite_submissao, publico_alvo, status_edicao) VALUES (1, 1, 1, 'Computação e Sociedade', '2025-09-15', '2025-09-19', '2025-08-01', '2025-09-12', NULL, 'Alunos e profissionais de computação', 'Encerrada');
INSERT INTO edicao_evento (id_evento, id_local, numero_edicao, tema, data_inicio, data_fim, data_abertura_inscricoes, data_encerramento_inscricoes, data_limite_submissao, publico_alvo, status_edicao) VALUES (1, 1, 2, 'Inteligência Artificial no Dia a Dia', '2026-12-07', '2026-12-11', '2026-11-01', '2026-12-04', NULL, 'Alunos e profissionais de computação', 'Inscrições abertas');
INSERT INTO edicao_evento (id_evento, id_local, numero_edicao, tema, data_inicio, data_fim, data_abertura_inscricoes, data_encerramento_inscricoes, data_limite_submissao, publico_alvo, status_edicao) VALUES (2, 1, 1, 'Qualidade de Software', '2026-05-11', '2026-05-15', '2026-04-01', '2026-05-08', NULL, 'Alunos de engenharia de software', 'Encerrada');
INSERT INTO edicao_evento (id_evento, id_local, numero_edicao, tema, data_inicio, data_fim, data_abertura_inscricoes, data_encerramento_inscricoes, data_limite_submissao, publico_alvo, status_edicao) VALUES (3, 2, 1, 'Sistemas e Negócios', '2026-06-08', '2026-06-12', '2026-05-04', '2026-06-05', NULL, 'Alunos de sistemas de informação', 'Encerrada');
INSERT INTO edicao_evento (id_evento, id_local, numero_edicao, tema, data_inicio, data_fim, data_abertura_inscricoes, data_encerramento_inscricoes, data_limite_submissao, publico_alvo, status_edicao) VALUES (4, 2, 1, 'Construção Sustentável', '2026-08-17', '2026-08-21', '2026-07-13', '2026-08-14', NULL, 'Alunos de engenharia civil', 'Encerrada');
INSERT INTO edicao_evento (id_evento, id_local, numero_edicao, tema, data_inicio, data_fim, data_abertura_inscricoes, data_encerramento_inscricoes, data_limite_submissao, publico_alvo, status_edicao) VALUES (5, 2, 1, 'Direito Digital e LGPD', '2026-09-21', '2026-09-25', '2026-08-17', '2026-09-18', NULL, 'Alunos de direito e comunidade', 'Encerrada');
INSERT INTO edicao_evento (id_evento, id_local, numero_edicao, tema, data_inicio, data_fim, data_abertura_inscricoes, data_encerramento_inscricoes, data_limite_submissao, publico_alvo, status_edicao) VALUES (6, 11, 1, 'Ciência para Todos', '2025-10-20', '2025-10-22', '2025-08-15', '2025-10-17', '2025-09-15', 'Toda a comunidade acadêmica', 'Encerrada');
INSERT INTO edicao_evento (id_evento, id_local, numero_edicao, tema, data_inicio, data_fim, data_abertura_inscricoes, data_encerramento_inscricoes, data_limite_submissao, publico_alvo, status_edicao) VALUES (6, 11, 2, 'Ciência e Inovação', '2026-10-19', '2026-10-21', '2026-08-17', '2026-10-16', '2026-09-14', 'Toda a comunidade acadêmica', 'Encerrada');
INSERT INTO edicao_evento (id_evento, id_local, numero_edicao, tema, data_inicio, data_fim, data_abertura_inscricoes, data_encerramento_inscricoes, data_limite_submissao, publico_alvo, status_edicao) VALUES (7, 11, 1, 'IA Responsável', '2026-12-14', '2026-12-15', '2026-11-01', '2026-12-11', '2026-11-16', 'Pesquisadores e alunos de IA', 'Inscrições abertas');
INSERT INTO edicao_evento (id_evento, id_local, numero_edicao, tema, data_inicio, data_fim, data_abertura_inscricoes, data_encerramento_inscricoes, data_limite_submissao, publico_alvo, status_edicao) VALUES (8, 12, 1, 'Cuidado Integral ao Paciente', '2026-03-23', '2026-03-25', '2026-02-16', '2026-03-20', NULL, 'Alunos de enfermagem', 'Encerrada');
INSERT INTO edicao_evento (id_evento, id_local, numero_edicao, tema, data_inicio, data_fim, data_abertura_inscricoes, data_encerramento_inscricoes, data_limite_submissao, publico_alvo, status_edicao) VALUES (9, 13, 1, 'Educação Inclusiva', '2026-04-27', '2026-04-29', '2026-03-23', '2026-04-24', NULL, 'Alunos de licenciatura e professores', 'Encerrada');
INSERT INTO edicao_evento (id_evento, id_local, numero_edicao, tema, data_inicio, data_fim, data_abertura_inscricoes, data_encerramento_inscricoes, data_limite_submissao, publico_alvo, status_edicao) VALUES (10, 1, 1, 'Startups e Universidade', '2027-03-15', '2027-03-17', '2027-02-01', '2027-03-12', NULL, 'Comunidade acadêmica e empresas', 'Planejada');
INSERT INTO edicao_evento (id_evento, id_local, numero_edicao, tema, data_inicio, data_fim, data_abertura_inscricoes, data_encerramento_inscricoes, data_limite_submissao, publico_alvo, status_edicao) VALUES (11, 1, 1, 'Segurança na Prática', '2026-11-24', '2026-11-26', '2026-10-20', '2026-11-23', NULL, 'Alunos e profissionais de TI', 'Em andamento');
INSERT INTO edicao_evento (id_evento, id_local, numero_edicao, tema, data_inicio, data_fim, data_abertura_inscricoes, data_encerramento_inscricoes, data_limite_submissao, publico_alvo, status_edicao) VALUES (12, 11, 1, 'Saúde Mental e Bem-estar', '2026-07-06', '2026-07-07', '2026-06-01', '2026-07-03', NULL, 'Toda a comunidade', 'Encerrada');
INSERT INTO edicao_evento (id_evento, id_local, numero_edicao, tema, data_inicio, data_fim, data_abertura_inscricoes, data_encerramento_inscricoes, data_limite_submissao, publico_alvo, status_edicao) VALUES (13, 10, 1, 'Pesquisa na Graduação', '2026-11-30', '2026-12-01', '2026-11-01', '2026-11-27', '2026-11-10', 'Alunos de graduação', 'Inscrições abertas');

-- atividade
INSERT INTO atividade (id_edicao, id_tipo_atividade, titulo, modalidade, carga_horaria, vagas, valor_interno, valor_externo, frequencia_minima, controla_presenca, status_atividade) VALUES (1, 3, 'Python Básico', 'Presencial', 4, 30, 20, 40, 75, TRUE, 'Encerrada');
INSERT INTO atividade (id_edicao, id_tipo_atividade, titulo, modalidade, carga_horaria, vagas, valor_interno, valor_externo, frequencia_minima, controla_presenca, status_atividade) VALUES (1, 3, 'Python para Ciência de Dados', 'Presencial', 4, 30, 25, 50, 75, TRUE, 'Encerrada');
INSERT INTO atividade (id_edicao, id_tipo_atividade, titulo, modalidade, carga_horaria, vagas, valor_interno, valor_externo, frequencia_minima, controla_presenca, status_atividade) VALUES (1, 4, 'Git e GitHub na Prática', 'Presencial', 4, 25, 0, 0, 75, TRUE, 'Encerrada');
INSERT INTO atividade (id_edicao, id_tipo_atividade, titulo, modalidade, carga_horaria, vagas, valor_interno, valor_externo, frequencia_minima, controla_presenca, status_atividade) VALUES (2, 3, 'Introdução ao Machine Learning', 'Presencial', 4, 30, 30, 60, 75, TRUE, 'Ativa');
INSERT INTO atividade (id_edicao, id_tipo_atividade, titulo, modalidade, carga_horaria, vagas, valor_interno, valor_externo, frequencia_minima, controla_presenca, status_atividade) VALUES (2, 3, 'Deep Learning com PyTorch', 'Presencial', 4, 25, 0, 0, 75, TRUE, 'Ativa');
INSERT INTO atividade (id_edicao, id_tipo_atividade, titulo, modalidade, carga_horaria, vagas, valor_interno, valor_externo, frequencia_minima, controla_presenca, status_atividade) VALUES (2, 4, 'Banco de Dados com MySQL', 'Presencial', 4, 3, 10, 20, 75, TRUE, 'Ativa');
INSERT INTO atividade (id_edicao, id_tipo_atividade, titulo, modalidade, carga_horaria, vagas, valor_interno, valor_externo, frequencia_minima, controla_presenca, status_atividade) VALUES (2, 4, 'SQL Avançado', 'Presencial', 4, 25, 0, 0, 75, TRUE, 'Ativa');
INSERT INTO atividade (id_edicao, id_tipo_atividade, titulo, modalidade, carga_horaria, vagas, valor_interno, valor_externo, frequencia_minima, controla_presenca, status_atividade) VALUES (2, 13, 'Hackathon IA para o Bem', 'Presencial', 12, 40, 0, 0, 75, TRUE, 'Ativa');
INSERT INTO atividade (id_edicao, id_tipo_atividade, titulo, modalidade, carga_horaria, vagas, valor_interno, valor_externo, frequencia_minima, controla_presenca, status_atividade) VALUES (7, 6, 'Apresentações Orais - CIC 2025', 'Presencial', 4, NULL, 0, 0, 75, FALSE, 'Encerrada');
INSERT INTO atividade (id_edicao, id_tipo_atividade, titulo, modalidade, carga_horaria, vagas, valor_interno, valor_externo, frequencia_minima, controla_presenca, status_atividade) VALUES (8, 3, 'Metodologia de Pesquisa', 'Presencial', 4, 40, 0, 0, 75, TRUE, 'Encerrada');
INSERT INTO atividade (id_edicao, id_tipo_atividade, titulo, modalidade, carga_horaria, vagas, valor_interno, valor_externo, frequencia_minima, controla_presenca, status_atividade) VALUES (8, 3, 'Escrita Científica com LaTeX', 'Presencial', 4, 30, 0, 0, 75, TRUE, 'Encerrada');
INSERT INTO atividade (id_edicao, id_tipo_atividade, titulo, modalidade, carga_horaria, vagas, valor_interno, valor_externo, frequencia_minima, controla_presenca, status_atividade) VALUES (8, 6, 'Apresentações Orais - CIC 2026', 'Presencial', 4, NULL, 0, 0, 75, FALSE, 'Encerrada');
INSERT INTO atividade (id_edicao, id_tipo_atividade, titulo, modalidade, carga_horaria, vagas, valor_interno, valor_externo, frequencia_minima, controla_presenca, status_atividade) VALUES (13, 1, 'Ameaças Cibernéticas em 2026', 'Híbrida', 2, NULL, 0, 0, 75, FALSE, 'Encerrada');
INSERT INTO atividade (id_edicao, id_tipo_atividade, titulo, modalidade, carga_horaria, vagas, valor_interno, valor_externo, frequencia_minima, controla_presenca, status_atividade) VALUES (13, 4, 'Segurança em Aplicações Web', 'Presencial', 4, 25, 0, 0, 75, TRUE, 'Ativa');
INSERT INTO atividade (id_edicao, id_tipo_atividade, titulo, modalidade, carga_horaria, vagas, valor_interno, valor_externo, frequencia_minima, controla_presenca, status_atividade) VALUES (13, 3, 'Pentest com Kali Linux', 'Presencial', 8, 20, 0, 0, 75, TRUE, 'Ativa');

-- sessao_atividade
INSERT INTO sessao_atividade (id_atividade, id_local, data_hora_inicio, data_hora_fim) VALUES (1, 3, '2025-09-16 19:00:00', '2025-09-16 23:00:00');
INSERT INTO sessao_atividade (id_atividade, id_local, data_hora_inicio, data_hora_fim) VALUES (2, 3, '2025-09-18 19:00:00', '2025-09-18 23:00:00');
INSERT INTO sessao_atividade (id_atividade, id_local, data_hora_inicio, data_hora_fim) VALUES (3, 4, '2025-09-17 14:00:00', '2025-09-17 18:00:00');
INSERT INTO sessao_atividade (id_atividade, id_local, data_hora_inicio, data_hora_fim) VALUES (4, 3, '2026-12-08 19:00:00', '2026-12-08 23:00:00');
INSERT INTO sessao_atividade (id_atividade, id_local, data_hora_inicio, data_hora_fim) VALUES (5, 4, '2026-12-10 19:00:00', '2026-12-10 23:00:00');
INSERT INTO sessao_atividade (id_atividade, id_local, data_hora_inicio, data_hora_fim) VALUES (6, 3, '2026-12-07 14:00:00', '2026-12-07 18:00:00');
INSERT INTO sessao_atividade (id_atividade, id_local, data_hora_inicio, data_hora_fim) VALUES (7, 3, '2026-12-09 14:00:00', '2026-12-09 18:00:00');
INSERT INTO sessao_atividade (id_atividade, id_local, data_hora_inicio, data_hora_fim) VALUES (8, 13, '2026-12-11 08:00:00', '2026-12-11 20:00:00');
INSERT INTO sessao_atividade (id_atividade, id_local, data_hora_inicio, data_hora_fim) VALUES (9, 2, '2025-10-22 08:00:00', '2025-10-22 12:00:00');
INSERT INTO sessao_atividade (id_atividade, id_local, data_hora_inicio, data_hora_fim) VALUES (10, 6, '2026-10-19 14:00:00', '2026-10-19 18:00:00');
INSERT INTO sessao_atividade (id_atividade, id_local, data_hora_inicio, data_hora_fim) VALUES (11, 4, '2026-10-20 19:00:00', '2026-10-20 23:00:00');
INSERT INTO sessao_atividade (id_atividade, id_local, data_hora_inicio, data_hora_fim) VALUES (12, 2, '2026-10-21 08:00:00', '2026-10-21 12:00:00');
INSERT INTO sessao_atividade (id_atividade, id_local, data_hora_inicio, data_hora_fim) VALUES (13, 1, '2026-11-24 19:00:00', '2026-11-24 21:00:00');
INSERT INTO sessao_atividade (id_atividade, id_local, data_hora_inicio, data_hora_fim) VALUES (14, 5, '2026-11-25 19:00:00', '2026-11-25 23:00:00');
INSERT INTO sessao_atividade (id_atividade, id_local, data_hora_inicio, data_hora_fim) VALUES (15, 5, '2026-11-26 08:00:00', '2026-11-26 16:00:00');

-- atividade_pre_requisito
INSERT INTO atividade_pre_requisito (id_atividade, id_atividade_requisito) VALUES (2, 1);
INSERT INTO atividade_pre_requisito (id_atividade, id_atividade_requisito) VALUES (4, 1);
INSERT INTO atividade_pre_requisito (id_atividade, id_atividade_requisito) VALUES (4, 2);
INSERT INTO atividade_pre_requisito (id_atividade, id_atividade_requisito) VALUES (5, 1);
INSERT INTO atividade_pre_requisito (id_atividade, id_atividade_requisito) VALUES (5, 2);
INSERT INTO atividade_pre_requisito (id_atividade, id_atividade_requisito) VALUES (5, 4);
INSERT INTO atividade_pre_requisito (id_atividade, id_atividade_requisito) VALUES (7, 6);
INSERT INTO atividade_pre_requisito (id_atividade, id_atividade_requisito) VALUES (8, 4);
INSERT INTO atividade_pre_requisito (id_atividade, id_atividade_requisito) VALUES (8, 3);
INSERT INTO atividade_pre_requisito (id_atividade, id_atividade_requisito) VALUES (8, 6);
INSERT INTO atividade_pre_requisito (id_atividade, id_atividade_requisito) VALUES (11, 10);
INSERT INTO atividade_pre_requisito (id_atividade, id_atividade_requisito) VALUES (12, 10);
INSERT INTO atividade_pre_requisito (id_atividade, id_atividade_requisito) VALUES (14, 13);
INSERT INTO atividade_pre_requisito (id_atividade, id_atividade_requisito) VALUES (15, 14);
INSERT INTO atividade_pre_requisito (id_atividade, id_atividade_requisito) VALUES (15, 13);

-- atividade_responsavel
INSERT INTO atividade_responsavel (id_atividade, id_pessoa, funcao) VALUES (1, 2, 'Instrutor');
INSERT INTO atividade_responsavel (id_atividade, id_pessoa, funcao) VALUES (2, 3, 'Instrutor');
INSERT INTO atividade_responsavel (id_atividade, id_pessoa, funcao) VALUES (3, 13, 'Instrutor');
INSERT INTO atividade_responsavel (id_atividade, id_pessoa, funcao) VALUES (4, 3, 'Instrutor');
INSERT INTO atividade_responsavel (id_atividade, id_pessoa, funcao) VALUES (4, 8, 'Monitor');
INSERT INTO atividade_responsavel (id_atividade, id_pessoa, funcao) VALUES (5, 15, 'Instrutor');
INSERT INTO atividade_responsavel (id_atividade, id_pessoa, funcao) VALUES (6, 4, 'Instrutor');
INSERT INTO atividade_responsavel (id_atividade, id_pessoa, funcao) VALUES (7, 4, 'Instrutor');
INSERT INTO atividade_responsavel (id_atividade, id_pessoa, funcao) VALUES (8, 1, 'Mediador');
INSERT INTO atividade_responsavel (id_atividade, id_pessoa, funcao) VALUES (9, 2, 'Mediador');
INSERT INTO atividade_responsavel (id_atividade, id_pessoa, funcao) VALUES (10, 1, 'Instrutor');
INSERT INTO atividade_responsavel (id_atividade, id_pessoa, funcao) VALUES (11, 4, 'Instrutor');
INSERT INTO atividade_responsavel (id_atividade, id_pessoa, funcao) VALUES (12, 3, 'Mediador');
INSERT INTO atividade_responsavel (id_atividade, id_pessoa, funcao) VALUES (13, 15, 'Palestrante');
INSERT INTO atividade_responsavel (id_atividade, id_pessoa, funcao) VALUES (14, 13, 'Instrutor');
INSERT INTO atividade_responsavel (id_atividade, id_pessoa, funcao) VALUES (15, 13, 'Instrutor');

-- pessoa_papel_edicao
INSERT INTO pessoa_papel_edicao (id_pessoa, id_edicao, id_papel) VALUES (1, 1, 2);
INSERT INTO pessoa_papel_edicao (id_pessoa, id_edicao, id_papel) VALUES (12, 1, 7);
INSERT INTO pessoa_papel_edicao (id_pessoa, id_edicao, id_papel) VALUES (5, 1, 1);
INSERT INTO pessoa_papel_edicao (id_pessoa, id_edicao, id_papel) VALUES (1, 2, 2);
INSERT INTO pessoa_papel_edicao (id_pessoa, id_edicao, id_papel) VALUES (6, 2, 1);
INSERT INTO pessoa_papel_edicao (id_pessoa, id_edicao, id_papel) VALUES (2, 7, 3);
INSERT INTO pessoa_papel_edicao (id_pessoa, id_edicao, id_papel) VALUES (3, 7, 5);
INSERT INTO pessoa_papel_edicao (id_pessoa, id_edicao, id_papel) VALUES (4, 7, 5);
INSERT INTO pessoa_papel_edicao (id_pessoa, id_edicao, id_papel) VALUES (2, 8, 3);
INSERT INTO pessoa_papel_edicao (id_pessoa, id_edicao, id_papel) VALUES (1, 8, 5);
INSERT INTO pessoa_papel_edicao (id_pessoa, id_edicao, id_papel) VALUES (4, 8, 5);
INSERT INTO pessoa_papel_edicao (id_pessoa, id_edicao, id_papel) VALUES (14, 8, 5);
INSERT INTO pessoa_papel_edicao (id_pessoa, id_edicao, id_papel) VALUES (4, 13, 2);
INSERT INTO pessoa_papel_edicao (id_pessoa, id_edicao, id_papel) VALUES (12, 13, 11);
INSERT INTO pessoa_papel_edicao (id_pessoa, id_edicao, id_papel) VALUES (2, 15, 5);

-- inscricao
INSERT INTO inscricao (id_pessoa, id_atividade, data_inscricao, status_inscricao) VALUES (5, 1, '2025-08-02 10:07:00', 'Confirmada');
INSERT INTO inscricao (id_pessoa, id_atividade, data_inscricao, status_inscricao) VALUES (6, 1, '2025-08-05 12:24:00', 'Confirmada');
INSERT INTO inscricao (id_pessoa, id_atividade, data_inscricao, status_inscricao) VALUES (7, 1, '2025-08-08 14:41:00', 'Confirmada');
INSERT INTO inscricao (id_pessoa, id_atividade, data_inscricao, status_inscricao) VALUES (8, 1, '2025-08-11 16:58:00', 'Confirmada');
INSERT INTO inscricao (id_pessoa, id_atividade, data_inscricao, status_inscricao) VALUES (13, 1, '2025-08-14 18:15:00', 'Confirmada');
INSERT INTO inscricao (id_pessoa, id_atividade, data_inscricao, status_inscricao) VALUES (9, 1, '2025-08-17 10:32:00', 'Cancelada');
INSERT INTO inscricao (id_pessoa, id_atividade, data_inscricao, status_inscricao) VALUES (10, 1, '2025-08-20 12:49:00', 'Cancelada');
INSERT INTO inscricao (id_pessoa, id_atividade, data_inscricao, status_inscricao) VALUES (5, 2, '2025-08-03 11:14:00', 'Confirmada');
INSERT INTO inscricao (id_pessoa, id_atividade, data_inscricao, status_inscricao) VALUES (6, 2, '2025-08-06 13:31:00', 'Confirmada');
INSERT INTO inscricao (id_pessoa, id_atividade, data_inscricao, status_inscricao) VALUES (13, 2, '2025-08-09 15:48:00', 'Confirmada');
INSERT INTO inscricao (id_pessoa, id_atividade, data_inscricao, status_inscricao) VALUES (7, 2, '2025-08-12 17:05:00', 'Cancelada');
INSERT INTO inscricao (id_pessoa, id_atividade, data_inscricao, status_inscricao) VALUES (5, 3, '2025-08-04 12:21:00', 'Confirmada');
INSERT INTO inscricao (id_pessoa, id_atividade, data_inscricao, status_inscricao) VALUES (6, 3, '2025-08-07 14:38:00', 'Confirmada');
INSERT INTO inscricao (id_pessoa, id_atividade, data_inscricao, status_inscricao) VALUES (7, 3, '2025-08-10 16:55:00', 'Confirmada');
INSERT INTO inscricao (id_pessoa, id_atividade, data_inscricao, status_inscricao) VALUES (8, 3, '2025-08-13 18:12:00', 'Confirmada');
INSERT INTO inscricao (id_pessoa, id_atividade, data_inscricao, status_inscricao) VALUES (11, 3, '2025-08-16 10:29:00', 'Cancelada');
INSERT INTO inscricao (id_pessoa, id_atividade, data_inscricao, status_inscricao) VALUES (5, 4, '2026-11-05 13:28:00', 'Confirmada');
INSERT INTO inscricao (id_pessoa, id_atividade, data_inscricao, status_inscricao) VALUES (6, 4, '2026-11-08 15:45:00', 'Pendente');
INSERT INTO inscricao (id_pessoa, id_atividade, data_inscricao, status_inscricao) VALUES (13, 4, '2026-11-11 17:02:00', 'Pendente');
INSERT INTO inscricao (id_pessoa, id_atividade, data_inscricao, status_inscricao) VALUES (7, 4, '2026-11-14 09:19:00', 'Cancelada');
INSERT INTO inscricao (id_pessoa, id_atividade, data_inscricao, status_inscricao) VALUES (9, 4, '2026-11-17 11:36:00', 'Cancelada');
INSERT INTO inscricao (id_pessoa, id_atividade, data_inscricao, status_inscricao) VALUES (5, 5, '2026-11-06 14:35:00', 'Confirmada');
INSERT INTO inscricao (id_pessoa, id_atividade, data_inscricao, status_inscricao) VALUES (5, 6, '2026-11-07 15:42:00', 'Confirmada');
INSERT INTO inscricao (id_pessoa, id_atividade, data_inscricao, status_inscricao) VALUES (6, 6, '2026-11-10 17:59:00', 'Confirmada');
INSERT INTO inscricao (id_pessoa, id_atividade, data_inscricao, status_inscricao) VALUES (8, 6, '2026-11-13 09:16:00', 'Pendente');
INSERT INTO inscricao (id_pessoa, id_atividade, data_inscricao, status_inscricao) VALUES (14, 6, '2026-11-16 11:33:00', 'Lista de espera');
INSERT INTO inscricao (id_pessoa, id_atividade, data_inscricao, status_inscricao) VALUES (7, 6, '2026-11-19 13:50:00', 'Cancelada');
INSERT INTO inscricao (id_pessoa, id_atividade, data_inscricao, status_inscricao) VALUES (6, 7, '2026-11-08 16:49:00', 'Confirmada');
INSERT INTO inscricao (id_pessoa, id_atividade, data_inscricao, status_inscricao) VALUES (7, 7, '2026-11-11 18:06:00', 'Cancelada');
INSERT INTO inscricao (id_pessoa, id_atividade, data_inscricao, status_inscricao) VALUES (5, 8, '2026-11-09 17:56:00', 'Confirmada');
INSERT INTO inscricao (id_pessoa, id_atividade, data_inscricao, status_inscricao) VALUES (6, 8, '2026-11-12 09:13:00', 'Confirmada');
INSERT INTO inscricao (id_pessoa, id_atividade, data_inscricao, status_inscricao) VALUES (5, 9, '2025-08-24 18:03:00', 'Confirmada');
INSERT INTO inscricao (id_pessoa, id_atividade, data_inscricao, status_inscricao) VALUES (6, 9, '2025-08-27 10:20:00', 'Confirmada');
INSERT INTO inscricao (id_pessoa, id_atividade, data_inscricao, status_inscricao) VALUES (13, 9, '2025-08-30 12:37:00', 'Confirmada');
INSERT INTO inscricao (id_pessoa, id_atividade, data_inscricao, status_inscricao) VALUES (7, 9, '2025-09-02 14:54:00', 'Confirmada');
INSERT INTO inscricao (id_pessoa, id_atividade, data_inscricao, status_inscricao) VALUES (8, 9, '2025-09-05 16:11:00', 'Cancelada');
INSERT INTO inscricao (id_pessoa, id_atividade, data_inscricao, status_inscricao) VALUES (7, 10, '2026-08-27 09:10:00', 'Confirmada');
INSERT INTO inscricao (id_pessoa, id_atividade, data_inscricao, status_inscricao) VALUES (8, 10, '2026-08-30 11:27:00', 'Confirmada');
INSERT INTO inscricao (id_pessoa, id_atividade, data_inscricao, status_inscricao) VALUES (9, 10, '2026-09-02 13:44:00', 'Confirmada');
INSERT INTO inscricao (id_pessoa, id_atividade, data_inscricao, status_inscricao) VALUES (10, 10, '2026-09-05 15:01:00', 'Confirmada');
INSERT INTO inscricao (id_pessoa, id_atividade, data_inscricao, status_inscricao) VALUES (11, 10, '2026-09-08 17:18:00', 'Confirmada');
INSERT INTO inscricao (id_pessoa, id_atividade, data_inscricao, status_inscricao) VALUES (12, 10, '2026-09-11 09:35:00', 'Cancelada');
INSERT INTO inscricao (id_pessoa, id_atividade, data_inscricao, status_inscricao) VALUES (9, 11, '2026-08-28 10:17:00', 'Confirmada');
INSERT INTO inscricao (id_pessoa, id_atividade, data_inscricao, status_inscricao) VALUES (10, 11, '2026-08-31 12:34:00', 'Confirmada');
INSERT INTO inscricao (id_pessoa, id_atividade, data_inscricao, status_inscricao) VALUES (11, 11, '2026-09-03 14:51:00', 'Confirmada');
INSERT INTO inscricao (id_pessoa, id_atividade, data_inscricao, status_inscricao) VALUES (8, 11, '2026-09-06 16:08:00', 'Cancelada');
INSERT INTO inscricao (id_pessoa, id_atividade, data_inscricao, status_inscricao) VALUES (7, 12, '2026-08-29 11:24:00', 'Confirmada');
INSERT INTO inscricao (id_pessoa, id_atividade, data_inscricao, status_inscricao) VALUES (9, 12, '2026-09-01 13:41:00', 'Confirmada');
INSERT INTO inscricao (id_pessoa, id_atividade, data_inscricao, status_inscricao) VALUES (10, 12, '2026-09-04 15:58:00', 'Confirmada');
INSERT INTO inscricao (id_pessoa, id_atividade, data_inscricao, status_inscricao) VALUES (11, 12, '2026-09-07 17:15:00', 'Cancelada');
INSERT INTO inscricao (id_pessoa, id_atividade, data_inscricao, status_inscricao) VALUES (5, 13, '2026-11-02 12:31:00', 'Confirmada');
INSERT INTO inscricao (id_pessoa, id_atividade, data_inscricao, status_inscricao) VALUES (6, 13, '2026-11-05 14:48:00', 'Confirmada');
INSERT INTO inscricao (id_pessoa, id_atividade, data_inscricao, status_inscricao) VALUES (8, 13, '2026-11-08 16:05:00', 'Confirmada');
INSERT INTO inscricao (id_pessoa, id_atividade, data_inscricao, status_inscricao) VALUES (14, 13, '2026-11-11 18:22:00', 'Confirmada');
INSERT INTO inscricao (id_pessoa, id_atividade, data_inscricao, status_inscricao) VALUES (7, 13, '2026-11-14 10:39:00', 'Cancelada');
INSERT INTO inscricao (id_pessoa, id_atividade, data_inscricao, status_inscricao) VALUES (5, 14, '2026-11-03 13:38:00', 'Confirmada');
INSERT INTO inscricao (id_pessoa, id_atividade, data_inscricao, status_inscricao) VALUES (6, 14, '2026-11-06 15:55:00', 'Confirmada');
INSERT INTO inscricao (id_pessoa, id_atividade, data_inscricao, status_inscricao) VALUES (14, 14, '2026-11-09 17:12:00', 'Confirmada');
INSERT INTO inscricao (id_pessoa, id_atividade, data_inscricao, status_inscricao) VALUES (8, 14, '2026-11-12 09:29:00', 'Cancelada');
INSERT INTO inscricao (id_pessoa, id_atividade, data_inscricao, status_inscricao) VALUES (5, 15, '2026-11-04 14:45:00', 'Confirmada');
INSERT INTO inscricao (id_pessoa, id_atividade, data_inscricao, status_inscricao) VALUES (6, 15, '2026-11-07 16:02:00', 'Cancelada');

-- pagamento
INSERT INTO pagamento (id_inscricao, id_forma_pagamento, valor, data_vencimento, data_pagamento, status_pagamento, codigo_transacao) VALUES (1, 2, 20, '2025-08-05', '2025-08-03 06:07:00', 'Pago', 'TX202500001');
INSERT INTO pagamento (id_inscricao, id_forma_pagamento, valor, data_vencimento, data_pagamento, status_pagamento, codigo_transacao) VALUES (2, 4, 20, '2025-08-08', '2025-08-06 08:24:00', 'Pago', 'TX202500002');
INSERT INTO pagamento (id_inscricao, id_forma_pagamento, valor, data_vencimento, data_pagamento, status_pagamento, codigo_transacao) VALUES (3, 3, 20, '2025-08-11', '2025-08-09 10:41:00', 'Pago', 'TX202500003');
INSERT INTO pagamento (id_inscricao, id_forma_pagamento, valor, data_vencimento, data_pagamento, status_pagamento, codigo_transacao) VALUES (4, 1, 20, '2025-08-14', '2025-08-12 12:58:00', 'Pago', 'TX202500004');
INSERT INTO pagamento (id_inscricao, id_forma_pagamento, valor, data_vencimento, data_pagamento, status_pagamento, codigo_transacao) VALUES (5, 2, 40, '2025-08-17', '2025-08-15 14:15:00', 'Pago', 'TX202500005');
INSERT INTO pagamento (id_inscricao, id_forma_pagamento, valor, data_vencimento, data_pagamento, status_pagamento, codigo_transacao) VALUES (6, 4, 20, '2025-08-20', NULL, 'Cancelado', NULL);
INSERT INTO pagamento (id_inscricao, id_forma_pagamento, valor, data_vencimento, data_pagamento, status_pagamento, codigo_transacao) VALUES (7, 3, 20, '2025-08-23', NULL, 'Cancelado', NULL);
INSERT INTO pagamento (id_inscricao, id_forma_pagamento, valor, data_vencimento, data_pagamento, status_pagamento, codigo_transacao) VALUES (8, 1, 25, '2025-08-06', '2025-08-04 07:14:00', 'Pago', 'TX202500008');
INSERT INTO pagamento (id_inscricao, id_forma_pagamento, valor, data_vencimento, data_pagamento, status_pagamento, codigo_transacao) VALUES (9, 2, 25, '2025-08-09', '2025-08-07 09:31:00', 'Pago', 'TX202500009');
INSERT INTO pagamento (id_inscricao, id_forma_pagamento, valor, data_vencimento, data_pagamento, status_pagamento, codigo_transacao) VALUES (10, 4, 50, '2025-08-12', '2025-08-10 11:48:00', 'Pago', 'TX202500010');
INSERT INTO pagamento (id_inscricao, id_forma_pagamento, valor, data_vencimento, data_pagamento, status_pagamento, codigo_transacao) VALUES (11, 3, 25, '2025-08-15', '2025-08-13 13:05:00', 'Estornado', 'TX202500011');
INSERT INTO pagamento (id_inscricao, id_forma_pagamento, valor, data_vencimento, data_pagamento, status_pagamento, codigo_transacao) VALUES (17, 2, 30, '2026-11-08', '2026-11-06 09:28:00', 'Pago', 'TX202600012');
INSERT INTO pagamento (id_inscricao, id_forma_pagamento, valor, data_vencimento, data_pagamento, status_pagamento, codigo_transacao) VALUES (18, 4, 30, '2026-11-11', NULL, 'Pendente', NULL);
INSERT INTO pagamento (id_inscricao, id_forma_pagamento, valor, data_vencimento, data_pagamento, status_pagamento, codigo_transacao) VALUES (19, 3, 60, '2026-11-14', NULL, 'Pendente', NULL);
INSERT INTO pagamento (id_inscricao, id_forma_pagamento, valor, data_vencimento, data_pagamento, status_pagamento, codigo_transacao) VALUES (20, 1, 30, '2026-11-17', NULL, 'Cancelado', NULL);
INSERT INTO pagamento (id_inscricao, id_forma_pagamento, valor, data_vencimento, data_pagamento, status_pagamento, codigo_transacao) VALUES (21, 2, 30, '2026-11-20', NULL, 'Cancelado', NULL);
INSERT INTO pagamento (id_inscricao, id_forma_pagamento, valor, data_vencimento, data_pagamento, status_pagamento, codigo_transacao) VALUES (23, 3, 10, '2026-11-10', '2026-11-08 11:42:00', 'Pago', 'TX202600017');
INSERT INTO pagamento (id_inscricao, id_forma_pagamento, valor, data_vencimento, data_pagamento, status_pagamento, codigo_transacao) VALUES (24, 1, 10, '2026-11-13', '2026-11-11 13:59:00', 'Pago', 'TX202600018');
INSERT INTO pagamento (id_inscricao, id_forma_pagamento, valor, data_vencimento, data_pagamento, status_pagamento, codigo_transacao) VALUES (25, 2, 10, '2026-11-16', NULL, 'Pendente', NULL);
INSERT INTO pagamento (id_inscricao, id_forma_pagamento, valor, data_vencimento, data_pagamento, status_pagamento, codigo_transacao) VALUES (27, 3, 10, '2026-11-22', NULL, 'Cancelado', NULL);

-- cancelamento
INSERT INTO cancelamento (id_inscricao, data_cancelamento, motivo, origem_cancelamento) VALUES (6, '2025-08-19 13:32:00', 'Conflito de horário com aula', 'Participante');
INSERT INTO cancelamento (id_inscricao, data_cancelamento, motivo, origem_cancelamento) VALUES (7, '2025-08-22 15:49:00', 'Problema de saúde', 'Participante');
INSERT INTO cancelamento (id_inscricao, data_cancelamento, motivo, origem_cancelamento) VALUES (11, '2025-08-14 20:05:00', 'Compromisso familiar', 'Participante');
INSERT INTO cancelamento (id_inscricao, data_cancelamento, motivo, origem_cancelamento) VALUES (16, '2025-08-18 13:29:00', 'Inscrição feita na atividade errada', 'Participante');
INSERT INTO cancelamento (id_inscricao, data_cancelamento, motivo, origem_cancelamento) VALUES (20, '2026-11-16 12:19:00', 'Viagem a trabalho', 'Participante');
INSERT INTO cancelamento (id_inscricao, data_cancelamento, motivo, origem_cancelamento) VALUES (21, '2026-11-19 14:36:00', 'Desistência', 'Participante');
INSERT INTO cancelamento (id_inscricao, data_cancelamento, motivo, origem_cancelamento) VALUES (27, '2026-11-21 16:50:00', 'Desistência', 'Participante');
INSERT INTO cancelamento (id_inscricao, data_cancelamento, motivo, origem_cancelamento) VALUES (29, '2026-11-13 21:06:00', 'Compromisso familiar', 'Participante');
INSERT INTO cancelamento (id_inscricao, data_cancelamento, motivo, origem_cancelamento) VALUES (36, '2025-09-07 19:11:00', 'Conflito de horário com aula', 'Participante');
INSERT INTO cancelamento (id_inscricao, data_cancelamento, motivo, origem_cancelamento) VALUES (42, '2026-09-13 12:35:00', 'Conflito de horário com aula', 'Participante');
INSERT INTO cancelamento (id_inscricao, data_cancelamento, motivo, origem_cancelamento) VALUES (46, '2026-09-08 19:08:00', 'Inscrição feita na atividade errada', 'Participante');
INSERT INTO cancelamento (id_inscricao, data_cancelamento, motivo, origem_cancelamento) VALUES (50, '2026-09-09 20:15:00', 'Viagem a trabalho', 'Participante');
INSERT INTO cancelamento (id_inscricao, data_cancelamento, motivo, origem_cancelamento) VALUES (55, '2026-11-16 13:39:00', 'Problema de saúde', 'Participante');
INSERT INTO cancelamento (id_inscricao, data_cancelamento, motivo, origem_cancelamento) VALUES (59, '2026-11-14 12:29:00', 'Compromisso familiar', 'Participante');
INSERT INTO cancelamento (id_inscricao, data_cancelamento, motivo, origem_cancelamento) VALUES (61, '2026-11-09 19:02:00', 'Problema de saúde', 'Participante');

-- presenca
INSERT INTO presenca (id_inscricao, id_sessao, hora_entrada, hora_saida) VALUES (1, 1, '19:05:00', '22:55:00');
INSERT INTO presenca (id_inscricao, id_sessao, hora_entrada, hora_saida) VALUES (2, 1, '19:12:00', '22:52:00');
INSERT INTO presenca (id_inscricao, id_sessao, hora_entrada, hora_saida) VALUES (3, 1, '19:04:00', '22:59:00');
INSERT INTO presenca (id_inscricao, id_sessao, hora_entrada, hora_saida) VALUES (4, 1, '19:11:00', '22:56:00');
INSERT INTO presenca (id_inscricao, id_sessao, hora_entrada, hora_saida) VALUES (8, 2, '19:05:00', '22:55:00');
INSERT INTO presenca (id_inscricao, id_sessao, hora_entrada, hora_saida) VALUES (9, 2, '19:12:00', '22:52:00');
INSERT INTO presenca (id_inscricao, id_sessao, hora_entrada, hora_saida) VALUES (10, 2, '19:01:00', '22:51:00');
INSERT INTO presenca (id_inscricao, id_sessao, hora_entrada, hora_saida) VALUES (12, 3, '14:05:00', '17:55:00');
INSERT INTO presenca (id_inscricao, id_sessao, hora_entrada, hora_saida) VALUES (13, 3, '14:12:00', '17:52:00');
INSERT INTO presenca (id_inscricao, id_sessao, hora_entrada, hora_saida) VALUES (14, 3, '14:04:00', '17:59:00');
INSERT INTO presenca (id_inscricao, id_sessao, hora_entrada, hora_saida) VALUES (15, 3, '14:11:00', '17:56:00');
INSERT INTO presenca (id_inscricao, id_sessao, hora_entrada, hora_saida) VALUES (37, 10, '14:04:00', '17:59:00');
INSERT INTO presenca (id_inscricao, id_sessao, hora_entrada, hora_saida) VALUES (38, 10, '14:11:00', '17:56:00');
INSERT INTO presenca (id_inscricao, id_sessao, hora_entrada, hora_saida) VALUES (39, 10, '14:03:00', '17:53:00');
INSERT INTO presenca (id_inscricao, id_sessao, hora_entrada, hora_saida) VALUES (40, 10, '14:10:00', '18:00:00');
INSERT INTO presenca (id_inscricao, id_sessao, hora_entrada, hora_saida) VALUES (43, 11, '19:03:00', '22:53:00');
INSERT INTO presenca (id_inscricao, id_sessao, hora_entrada, hora_saida) VALUES (44, 11, '19:10:00', '23:00:00');
INSERT INTO presenca (id_inscricao, id_sessao, hora_entrada, hora_saida) VALUES (45, 11, '19:02:00', '22:57:00');
INSERT INTO presenca (id_inscricao, id_sessao, hora_entrada, hora_saida) VALUES (5, 1, '19:05:00', '22:55:00');  -- lançada por engano para quem não compareceu (removida na seção de DELETE)

-- trabalho_academico
INSERT INTO trabalho_academico (id_edicao, id_area, id_orientador, id_atividade_apresentacao, titulo, resumo, modalidade_apresentacao, arquivo_url, data_submissao, status_avaliacao) VALUES (7, 1, 1, 9, 'Classificação de Imagens de Folhas com Redes Neurais', 'Este trabalho apresenta o estudo "Classificação de Imagens de Folhas com Redes Neurais", com a metodologia adotada, os resultados obtidos e as contribuições para a área.', 'Oral', 'https://eventos.universidade.edu.br/anais/trabalho001.pdf', '2025-09-01 16:30:00', 'Aprovado');
INSERT INTO trabalho_academico (id_edicao, id_area, id_orientador, id_atividade_apresentacao, titulo, resumo, modalidade_apresentacao, arquivo_url, data_submissao, status_avaliacao) VALUES (7, 2, 2, 9, 'Otimização de Consultas em Bancos de Dados', 'Este trabalho apresenta o estudo "Otimização de Consultas em Bancos de Dados", com a metodologia adotada, os resultados obtidos e as contribuições para a área.', 'Oral', 'https://eventos.universidade.edu.br/anais/trabalho002.pdf', '2025-09-03 16:30:00', 'Aprovado com ressalvas');
INSERT INTO trabalho_academico (id_edicao, id_area, id_orientador, id_atividade_apresentacao, titulo, resumo, modalidade_apresentacao, arquivo_url, data_submissao, status_avaliacao) VALUES (7, 7, 2, 9, 'Gamificação no Ensino de Matemática', 'Este trabalho apresenta o estudo "Gamificação no Ensino de Matemática", com a metodologia adotada, os resultados obtidos e as contribuições para a área.', 'Oral', 'https://eventos.universidade.edu.br/anais/trabalho003.pdf', '2025-09-05 16:30:00', 'Aprovado');
INSERT INTO trabalho_academico (id_edicao, id_area, id_orientador, id_atividade_apresentacao, titulo, resumo, modalidade_apresentacao, arquivo_url, data_submissao, status_avaliacao) VALUES (7, 5, 1, 9, 'Detecção de Phishing com Aprendizado de Máquina', 'Este trabalho apresenta o estudo "Detecção de Phishing com Aprendizado de Máquina", com a metodologia adotada, os resultados obtidos e as contribuições para a área.', 'Oral', 'https://eventos.universidade.edu.br/anais/trabalho004.pdf', '2025-09-08 16:30:00', 'Aprovado');
INSERT INTO trabalho_academico (id_edicao, id_area, id_orientador, id_atividade_apresentacao, titulo, resumo, modalidade_apresentacao, arquivo_url, data_submissao, status_avaliacao) VALUES (7, 8, 2, NULL, 'Uso de Aplicativos para Controle de Vacinação', 'Este trabalho apresenta o estudo "Uso de Aplicativos para Controle de Vacinação", com a metodologia adotada, os resultados obtidos e as contribuições para a área.', 'Pôster', 'https://eventos.universidade.edu.br/anais/trabalho005.pdf', '2025-09-12 16:30:00', 'Reprovado');
INSERT INTO trabalho_academico (id_edicao, id_area, id_orientador, id_atividade_apresentacao, titulo, resumo, modalidade_apresentacao, arquivo_url, data_submissao, status_avaliacao) VALUES (8, 1, 3, 12, 'Chatbot para Atendimento Acadêmico', 'Este trabalho apresenta o estudo "Chatbot para Atendimento Acadêmico", com a metodologia adotada, os resultados obtidos e as contribuições para a área.', 'Oral', 'https://eventos.universidade.edu.br/anais/trabalho006.pdf', '2026-08-28 16:30:00', 'Aprovado');
INSERT INTO trabalho_academico (id_edicao, id_area, id_orientador, id_atividade_apresentacao, titulo, resumo, modalidade_apresentacao, arquivo_url, data_submissao, status_avaliacao) VALUES (8, 14, 3, 12, 'Análise da Evasão em Cursos de Computação', 'Este trabalho apresenta o estudo "Análise da Evasão em Cursos de Computação", com a metodologia adotada, os resultados obtidos e as contribuições para a área.', 'Oral', 'https://eventos.universidade.edu.br/anais/trabalho007.pdf', '2026-09-01 16:30:00', 'Aprovado');
INSERT INTO trabalho_academico (id_edicao, id_area, id_orientador, id_atividade_apresentacao, titulo, resumo, modalidade_apresentacao, arquivo_url, data_submissao, status_avaliacao) VALUES (8, 13, 2, 12, 'Monitoramento de Hortas com Sensores IoT', 'Este trabalho apresenta o estudo "Monitoramento de Hortas com Sensores IoT", com a metodologia adotada, os resultados obtidos e as contribuições para a área.', 'Oral', 'https://eventos.universidade.edu.br/anais/trabalho008.pdf', '2026-09-04 16:30:00', 'Aprovado com ressalvas');
INSERT INTO trabalho_academico (id_edicao, id_area, id_orientador, id_atividade_apresentacao, titulo, resumo, modalidade_apresentacao, arquivo_url, data_submissao, status_avaliacao) VALUES (8, 3, 3, 12, 'Testes Automatizados em Projetos Acadêmicos', 'Este trabalho apresenta o estudo "Testes Automatizados em Projetos Acadêmicos", com a metodologia adotada, os resultados obtidos e as contribuições para a área.', 'Oral', 'https://eventos.universidade.edu.br/anais/trabalho009.pdf', '2026-09-08 16:30:00', 'Aprovado');
INSERT INTO trabalho_academico (id_edicao, id_area, id_orientador, id_atividade_apresentacao, titulo, resumo, modalidade_apresentacao, arquivo_url, data_submissao, status_avaliacao) VALUES (8, 4, 2, NULL, 'Desempenho de Redes Wi-Fi no Campus', 'Este trabalho apresenta o estudo "Desempenho de Redes Wi-Fi no Campus", com a metodologia adotada, os resultados obtidos e as contribuições para a área.', 'Pôster', 'https://eventos.universidade.edu.br/anais/trabalho010.pdf', '2026-09-10 16:30:00', 'Reprovado');
INSERT INTO trabalho_academico (id_edicao, id_area, id_orientador, id_atividade_apresentacao, titulo, resumo, modalidade_apresentacao, arquivo_url, data_submissao, status_avaliacao) VALUES (8, 15, 3, 12, 'Acessibilidade em Sistemas Web', 'Este trabalho apresenta o estudo "Acessibilidade em Sistemas Web", com a metodologia adotada, os resultados obtidos e as contribuições para a área.', 'Oral', 'https://eventos.universidade.edu.br/anais/trabalho011.pdf', '2026-09-11 16:30:00', 'Aprovado');
INSERT INTO trabalho_academico (id_edicao, id_area, id_orientador, id_atividade_apresentacao, titulo, resumo, modalidade_apresentacao, arquivo_url, data_submissao, status_avaliacao) VALUES (8, 11, 2, 12, 'LGPD e o Tratamento de Dados em Instituições de Ensino', 'Este trabalho apresenta o estudo "LGPD e o Tratamento de Dados em Instituições de Ensino", com a metodologia adotada, os resultados obtidos e as contribuições para a área.', 'Oral', 'https://eventos.universidade.edu.br/anais/trabalho012.pdf', '2026-09-12 16:30:00', 'Aprovado');
INSERT INTO trabalho_academico (id_edicao, id_area, id_orientador, id_atividade_apresentacao, titulo, resumo, modalidade_apresentacao, arquivo_url, data_submissao, status_avaliacao) VALUES (15, 7, 4, NULL, 'Robótica Educacional no Ensino Fundamental', 'Este trabalho apresenta o estudo "Robótica Educacional no Ensino Fundamental", com a metodologia adotada, os resultados obtidos e as contribuições para a área.', 'Pôster', 'https://eventos.universidade.edu.br/anais/trabalho013.pdf', '2026-11-03 16:30:00', 'Em avaliação');
INSERT INTO trabalho_academico (id_edicao, id_area, id_orientador, id_atividade_apresentacao, titulo, resumo, modalidade_apresentacao, arquivo_url, data_submissao, status_avaliacao) VALUES (15, 9, 4, NULL, 'Reaproveitamento de Água da Chuva no Campus', 'Este trabalho apresenta o estudo "Reaproveitamento de Água da Chuva no Campus", com a metodologia adotada, os resultados obtidos e as contribuições para a área.', 'Pôster', 'https://eventos.universidade.edu.br/anais/trabalho014.pdf', '2026-11-06 16:30:00', 'Em avaliação');
INSERT INTO trabalho_academico (id_edicao, id_area, id_orientador, id_atividade_apresentacao, titulo, resumo, modalidade_apresentacao, arquivo_url, data_submissao, status_avaliacao) VALUES (15, 10, 1, NULL, 'Gestão de Projetos com Métodos Ágeis', 'Este trabalho apresenta o estudo "Gestão de Projetos com Métodos Ágeis", com a metodologia adotada, os resultados obtidos e as contribuições para a área.', 'Pôster', 'https://eventos.universidade.edu.br/anais/trabalho015.pdf', '2026-11-08 16:30:00', 'Submetido');

-- trabalho_palavra_chave
INSERT INTO trabalho_palavra_chave (id_trabalho, palavra_chave) VALUES (1, 'Redes Neurais');
INSERT INTO trabalho_palavra_chave (id_trabalho, palavra_chave) VALUES (2, 'Índices');
INSERT INTO trabalho_palavra_chave (id_trabalho, palavra_chave) VALUES (3, 'Gamificação');
INSERT INTO trabalho_palavra_chave (id_trabalho, palavra_chave) VALUES (4, 'Phishing');
INSERT INTO trabalho_palavra_chave (id_trabalho, palavra_chave) VALUES (5, 'Vacinação');
INSERT INTO trabalho_palavra_chave (id_trabalho, palavra_chave) VALUES (6, 'Chatbot');
INSERT INTO trabalho_palavra_chave (id_trabalho, palavra_chave) VALUES (7, 'Evasão');
INSERT INTO trabalho_palavra_chave (id_trabalho, palavra_chave) VALUES (8, 'IoT');
INSERT INTO trabalho_palavra_chave (id_trabalho, palavra_chave) VALUES (9, 'Testes');
INSERT INTO trabalho_palavra_chave (id_trabalho, palavra_chave) VALUES (10, 'Wi-Fi');
INSERT INTO trabalho_palavra_chave (id_trabalho, palavra_chave) VALUES (11, 'Acessibilidade');
INSERT INTO trabalho_palavra_chave (id_trabalho, palavra_chave) VALUES (12, 'LGPD');
INSERT INTO trabalho_palavra_chave (id_trabalho, palavra_chave) VALUES (13, 'Robótica');
INSERT INTO trabalho_palavra_chave (id_trabalho, palavra_chave) VALUES (14, 'Sustentabilidade');
INSERT INTO trabalho_palavra_chave (id_trabalho, palavra_chave) VALUES (15, 'Métodos Ágeis');
INSERT INTO trabalho_palavra_chave (id_trabalho, palavra_chave) VALUES (1, 'Rede Neural');  -- redundante (já existe 'Redes Neurais'); removida na seção de DELETE

-- trabalho_autor
INSERT INTO trabalho_autor (id_trabalho, id_pessoa, ordem_autor, apresentador) VALUES (1, 5, 1, TRUE);
INSERT INTO trabalho_autor (id_trabalho, id_pessoa, ordem_autor, apresentador) VALUES (2, 6, 1, TRUE);
INSERT INTO trabalho_autor (id_trabalho, id_pessoa, ordem_autor, apresentador) VALUES (3, 11, 1, TRUE);
INSERT INTO trabalho_autor (id_trabalho, id_pessoa, ordem_autor, apresentador) VALUES (4, 7, 1, TRUE);
INSERT INTO trabalho_autor (id_trabalho, id_pessoa, ordem_autor, apresentador) VALUES (4, 13, 2, FALSE);
INSERT INTO trabalho_autor (id_trabalho, id_pessoa, ordem_autor, apresentador) VALUES (5, 10, 1, TRUE);
INSERT INTO trabalho_autor (id_trabalho, id_pessoa, ordem_autor, apresentador) VALUES (6, 5, 1, TRUE);
INSERT INTO trabalho_autor (id_trabalho, id_pessoa, ordem_autor, apresentador) VALUES (7, 6, 1, TRUE);
INSERT INTO trabalho_autor (id_trabalho, id_pessoa, ordem_autor, apresentador) VALUES (8, 8, 1, TRUE);
INSERT INTO trabalho_autor (id_trabalho, id_pessoa, ordem_autor, apresentador) VALUES (9, 7, 1, TRUE);
INSERT INTO trabalho_autor (id_trabalho, id_pessoa, ordem_autor, apresentador) VALUES (10, 8, 1, TRUE);
INSERT INTO trabalho_autor (id_trabalho, id_pessoa, ordem_autor, apresentador) VALUES (11, 9, 1, TRUE);
INSERT INTO trabalho_autor (id_trabalho, id_pessoa, ordem_autor, apresentador) VALUES (12, 10, 1, TRUE);
INSERT INTO trabalho_autor (id_trabalho, id_pessoa, ordem_autor, apresentador) VALUES (13, 11, 1, TRUE);
INSERT INTO trabalho_autor (id_trabalho, id_pessoa, ordem_autor, apresentador) VALUES (14, 10, 1, TRUE);
INSERT INTO trabalho_autor (id_trabalho, id_pessoa, ordem_autor, apresentador) VALUES (15, 8, 1, TRUE);

-- avaliacao_trabalho
INSERT INTO avaliacao_trabalho (id_trabalho, id_avaliador, nota, resultado, parecer, data_avaliacao) VALUES (1, 3, 9.0, 'Aprovar', 'Trabalho bem estruturado, metodologia adequada e resultados claros.', '2025-09-22 14:00:00');
INSERT INTO avaliacao_trabalho (id_trabalho, id_avaliador, nota, resultado, parecer, data_avaliacao) VALUES (2, 4, 7.0, 'Aprovar com ressalvas', 'Trabalho relevante; revisar a metodologia e ampliar a discussão dos resultados.', '2025-09-22 14:00:00');
INSERT INTO avaliacao_trabalho (id_trabalho, id_avaliador, nota, resultado, parecer, data_avaliacao) VALUES (3, 3, 8.0, 'Aprovar', 'Trabalho bem estruturado, metodologia adequada e resultados claros.', '2025-09-22 14:00:00');
INSERT INTO avaliacao_trabalho (id_trabalho, id_avaliador, nota, resultado, parecer, data_avaliacao) VALUES (4, 4, 9.5, 'Aprovar', 'Trabalho bem estruturado, metodologia adequada e resultados claros.', '2025-09-22 14:00:00');
INSERT INTO avaliacao_trabalho (id_trabalho, id_avaliador, nota, resultado, parecer, data_avaliacao) VALUES (5, 3, 4.5, 'Reprovar', 'Objetivos pouco claros e ausência de resultados que sustentem as conclusões.', '2025-09-22 14:00:00');
INSERT INTO avaliacao_trabalho (id_trabalho, id_avaliador, nota, resultado, parecer, data_avaliacao) VALUES (6, 1, 9.2, 'Aprovar', 'Trabalho bem estruturado, metodologia adequada e resultados claros.', '2026-09-21 14:00:00');
INSERT INTO avaliacao_trabalho (id_trabalho, id_avaliador, nota, resultado, parecer, data_avaliacao) VALUES (7, 4, 8.5, 'Aprovar', 'Trabalho bem estruturado, metodologia adequada e resultados claros.', '2026-09-21 14:00:00');
INSERT INTO avaliacao_trabalho (id_trabalho, id_avaliador, nota, resultado, parecer, data_avaliacao) VALUES (8, 14, 7.0, 'Aprovar com ressalvas', 'Trabalho relevante; revisar a metodologia e ampliar a discussão dos resultados.', '2026-09-21 14:00:00');
INSERT INTO avaliacao_trabalho (id_trabalho, id_avaliador, nota, resultado, parecer, data_avaliacao) VALUES (9, 1, 8.0, 'Aprovar', 'Trabalho bem estruturado, metodologia adequada e resultados claros.', '2026-09-21 14:00:00');
INSERT INTO avaliacao_trabalho (id_trabalho, id_avaliador, nota, resultado, parecer, data_avaliacao) VALUES (10, 4, 5.5, 'Reprovar', 'Objetivos pouco claros e ausência de resultados que sustentem as conclusões.', '2026-09-21 14:00:00');
INSERT INTO avaliacao_trabalho (id_trabalho, id_avaliador, nota, resultado, parecer, data_avaliacao) VALUES (11, 14, 9.0, 'Aprovar', 'Trabalho bem estruturado, metodologia adequada e resultados claros.', '2026-09-21 14:00:00');
INSERT INTO avaliacao_trabalho (id_trabalho, id_avaliador, nota, resultado, parecer, data_avaliacao) VALUES (12, 1, 8.4, 'Aprovar', 'Trabalho bem estruturado, metodologia adequada e resultados claros.', '2026-09-21 14:00:00');
INSERT INTO avaliacao_trabalho (id_trabalho, id_avaliador, nota, resultado, parecer, data_avaliacao) VALUES (13, 2, NULL, NULL, NULL, NULL);
INSERT INTO avaliacao_trabalho (id_trabalho, id_avaliador, nota, resultado, parecer, data_avaliacao) VALUES (14, 2, NULL, NULL, NULL, NULL);
INSERT INTO avaliacao_trabalho (id_trabalho, id_avaliador, nota, resultado, parecer, data_avaliacao) VALUES (15, 2, NULL, NULL, NULL, NULL);

-- certificado
INSERT INTO certificado (id_pessoa, id_atividade, id_edicao, codigo_validacao, tipo_certificado, carga_horaria, data_emissao) VALUES (2, 1, NULL, 'f7fdc456-69b5-551d-8fff-4e3686118400', 'Palestrante', 4, '2025-09-19 10:00:00');
INSERT INTO certificado (id_pessoa, id_atividade, id_edicao, codigo_validacao, tipo_certificado, carga_horaria, data_emissao) VALUES (5, 1, NULL, '6cb0f527-7675-5ae6-9225-15f331e96cd7', 'Participação', 4, '2025-09-19 10:00:00');
INSERT INTO certificado (id_pessoa, id_atividade, id_edicao, codigo_validacao, tipo_certificado, carga_horaria, data_emissao) VALUES (6, 1, NULL, '1166e9e5-fdf7-5918-a3f3-814af83a989a', 'Participação', 4, '2025-09-19 10:00:00');
INSERT INTO certificado (id_pessoa, id_atividade, id_edicao, codigo_validacao, tipo_certificado, carga_horaria, data_emissao) VALUES (7, 1, NULL, '76503fb6-76c0-50cc-b943-428a61eb7e54', 'Participação', 4, '2025-09-19 10:00:00');
INSERT INTO certificado (id_pessoa, id_atividade, id_edicao, codigo_validacao, tipo_certificado, carga_horaria, data_emissao) VALUES (8, 1, NULL, 'ae5f9f28-5ef6-5243-b9e4-7c866b394156', 'Participação', 4, '2025-09-19 10:00:00');
INSERT INTO certificado (id_pessoa, id_atividade, id_edicao, codigo_validacao, tipo_certificado, carga_horaria, data_emissao) VALUES (5, 3, NULL, '8bf2aeaf-c384-5bad-809e-53aa70869546', 'Participação', 4, '2025-09-20 10:00:00');
INSERT INTO certificado (id_pessoa, id_atividade, id_edicao, codigo_validacao, tipo_certificado, carga_horaria, data_emissao) VALUES (6, 3, NULL, '761ccdcc-cafa-5bfa-b45e-c9e6c2565218', 'Participação', 4, '2025-09-20 10:00:00');
INSERT INTO certificado (id_pessoa, id_atividade, id_edicao, codigo_validacao, tipo_certificado, carga_horaria, data_emissao) VALUES (7, 3, NULL, '8f03590b-da37-5b6a-8a66-7ecf5978fdd4', 'Participação', 4, '2025-09-20 10:00:00');
INSERT INTO certificado (id_pessoa, id_atividade, id_edicao, codigo_validacao, tipo_certificado, carga_horaria, data_emissao) VALUES (8, 3, NULL, 'bbddc60b-7207-5c03-89a8-61e7634d7c0f', 'Participação', 4, '2025-09-20 10:00:00');
INSERT INTO certificado (id_pessoa, id_atividade, id_edicao, codigo_validacao, tipo_certificado, carga_horaria, data_emissao) VALUES (13, 3, NULL, 'c1016232-902e-5c37-b0c1-970c18e85270', 'Palestrante', 4, '2025-09-20 10:00:00');
INSERT INTO certificado (id_pessoa, id_atividade, id_edicao, codigo_validacao, tipo_certificado, carga_horaria, data_emissao) VALUES (1, NULL, 1, 'c4c2969c-c624-5463-9916-c4eacc907a63', 'Organização', 20, '2025-09-22 10:00:00');
INSERT INTO certificado (id_pessoa, id_atividade, id_edicao, codigo_validacao, tipo_certificado, carga_horaria, data_emissao) VALUES (3, NULL, 7, '156536c2-3785-575d-be77-111cdb8e1fdf', 'Avaliação', 10, '2025-10-25 10:00:00');
INSERT INTO certificado (id_pessoa, id_atividade, id_edicao, codigo_validacao, tipo_certificado, carga_horaria, data_emissao) VALUES (5, 9, NULL, '73ae70ed-7ada-5c50-8c5a-107e34472475', 'Apresentação', 1, '2025-10-25 10:00:00');
INSERT INTO certificado (id_pessoa, id_atividade, id_edicao, codigo_validacao, tipo_certificado, carga_horaria, data_emissao) VALUES (9, 10, NULL, 'e004b57d-4c21-5e6d-a5a4-03cd553eaaf3', 'Participação', 4, '2026-10-22 10:00:00');
INSERT INTO certificado (id_pessoa, id_atividade, id_edicao, codigo_validacao, tipo_certificado, carga_horaria, data_emissao) VALUES (10, 10, NULL, '665691fb-7e3f-58e1-91c8-60f777af9f66', 'Participação', 4, '2026-10-22 10:00:00');


-- DML - ALTERAÇÃO DE REGISTROS (UPDATE)

-- 1) Bruno pagou a inscrição do minicurso "Introdução ao Machine Learning".
UPDATE pagamento SET status_pagamento = 'Pago', data_pagamento = '2026-11-25 10:32:00', codigo_transacao = 'TX202600099'
WHERE id_pagamento = 13;

-- 2) Com o pagamento feito, a inscrição dele é confirmada.
UPDATE inscricao SET status_inscricao = 'Confirmada'
WHERE id_inscricao = 18;

-- 3) A oficina "Banco de Dados com MySQL" lotou e ganhou mais 1 vaga.
UPDATE atividade SET vagas = 4
WHERE id_atividade = 6;

-- 4) Beatriz sai da lista de espera e fica aguardando o pagamento.
UPDATE inscricao SET status_inscricao = 'Pendente'
WHERE id_inscricao = 26;


-- DML - EXCLUSÃO DE REGISTROS (DELETE)

-- 1) e 2) Inscrição feita por engano por Diego na oficina de MySQL: primeiro o pagamento (que aponta para a inscrição), depois a inscrição.
DELETE FROM pagamento WHERE id_pagamento = 19;
DELETE FROM inscricao WHERE id_inscricao = 25;

-- 3) Presença lançada por engano (inscrição 5 não compareceu).
DELETE FROM presenca WHERE id_presenca = 19;

-- 4) Palavra-chave redundante no trabalho 1.
DELETE FROM trabalho_palavra_chave WHERE id_palavra_chave = 16;

-- 5) Monitor que desistiu do minicurso "Introdução ao Machine Learning".
DELETE FROM atividade_responsavel WHERE id_responsavel = 5;


-- DQL - CONSULTAS SIMPLES (SELECT, WHERE, ORDER BY)

-- 1) Atividades ativas da SECOMP 2026 (edição 2), em ordem alfabética.
SELECT titulo, carga_horaria, vagas, valor_interno, valor_externo
FROM atividade
WHERE id_edicao = 2 AND status_atividade = 'Ativa'
ORDER BY titulo ASC;

-- 2) Participantes externos, por instituição e nome.
SELECT nome, instituicao_origem, email
FROM pessoa
WHERE tipo_participante = 'Externo'
ORDER BY instituicao_origem ASC, nome ASC;

-- 3) Pagamentos pendentes, do vencimento mais próximo ao mais distante.
SELECT id_pagamento, id_inscricao, valor, data_vencimento
FROM pagamento
WHERE status_pagamento = 'Pendente'
ORDER BY data_vencimento ASC;


-- DQL - CONSULTAS COM JOIN (LEFT JOIN)

-- 1) Lista de inscritos do minicurso "Python Básico" (atividade 1).
SELECT a.titulo AS atividade, p.nome AS participante, i.status_inscricao
FROM inscricao i
LEFT JOIN pessoa p ON p.id_pessoa = i.id_pessoa
LEFT JOIN atividade a ON a.id_atividade = i.id_atividade
WHERE i.id_atividade = 1
ORDER BY p.nome ASC;

-- 2) Certificados emitidos, com o nome da pessoa, a atividade ou a edição, e a carga horária.
SELECT p.nome, c.tipo_certificado, a.titulo AS atividade, e.tema AS edicao, c.carga_horaria
FROM certificado c
LEFT JOIN pessoa p ON p.id_pessoa = c.id_pessoa
LEFT JOIN atividade a ON a.id_atividade = c.id_atividade
LEFT JOIN edicao_evento e ON e.id_edicao = c.id_edicao
ORDER BY p.nome ASC;

-- 3) Trabalhos com área temática, orientador e situação da avaliação.
SELECT t.titulo, ar.nome_area, o.nome AS orientador, t.status_avaliacao
FROM trabalho_academico t
LEFT JOIN area_tematica ar ON ar.id_area = t.id_area
LEFT JOIN pessoa o ON o.id_pessoa = t.id_orientador
ORDER BY t.titulo ASC;


-- DQL - RELATÓRIOS (INNER JOIN e GROUP BY)

-- 1) Inscritos por atividade na SECOMP 2026 (edição 2), sem contar os cancelados.
SELECT a.titulo AS atividade, a.vagas,
       COUNT(*) AS inscritos,
       SUM(CASE WHEN i.status_inscricao = 'Confirmada' THEN 1 ELSE 0 END) AS confirmados,
       SUM(CASE WHEN i.status_inscricao = 'Pendente' THEN 1 ELSE 0 END) AS pendentes,
       SUM(CASE WHEN i.status_inscricao = 'Lista de espera' THEN 1 ELSE 0 END) AS lista_espera
FROM atividade a
INNER JOIN inscricao i ON i.id_atividade = a.id_atividade
WHERE a.id_edicao = 2 AND i.status_inscricao <> 'Cancelada'
GROUP BY a.id_atividade, a.titulo, a.vagas
ORDER BY inscritos DESC, a.titulo ASC;

-- 2) Participação por curso: alunos distintos e total de inscrições confirmadas.
SELECT c.nome_curso,
       COUNT(DISTINCT p.id_pessoa) AS participantes,
       COUNT(*) AS inscricoes_confirmadas
FROM curso c
INNER JOIN pessoa p ON p.id_curso = c.id_curso
INNER JOIN inscricao i ON i.id_pessoa = p.id_pessoa
WHERE i.status_inscricao = 'Confirmada'
GROUP BY c.id_curso, c.nome_curso
ORDER BY inscricoes_confirmadas DESC, c.nome_curso ASC;

-- 3) Valores recebidos e pendentes por edição de evento.
SELECT ev.sigla, e.numero_edicao, e.tema,
       SUM(CASE WHEN pg.status_pagamento = 'Pago' THEN pg.valor ELSE 0 END) AS total_pago,
       SUM(CASE WHEN pg.status_pagamento = 'Pendente' THEN pg.valor ELSE 0 END) AS total_pendente
FROM evento ev
INNER JOIN edicao_evento e ON e.id_evento = ev.id_evento
INNER JOIN atividade a ON a.id_edicao = e.id_edicao
INNER JOIN inscricao i ON i.id_atividade = a.id_atividade
INNER JOIN pagamento pg ON pg.id_inscricao = i.id_inscricao
GROUP BY e.id_edicao, ev.sigla, e.numero_edicao, e.tema
ORDER BY total_pago DESC;

-- 4) Carga horária total certificada por pessoa.
SELECT p.nome,
       COUNT(*) AS certificados,
       SUM(c.carga_horaria) AS carga_horaria_total
FROM pessoa p
INNER JOIN certificado c ON c.id_pessoa = p.id_pessoa
GROUP BY p.id_pessoa, p.nome
ORDER BY carga_horaria_total DESC, p.nome ASC;