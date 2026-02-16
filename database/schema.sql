-- Criar extensão para UUID
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Criar tipos ENUM
CREATE TYPE role_tipo AS ENUM ('ADMIN', 'PROFESSOR', 'ALUNO', 'PAI');
CREATE TYPE matricula_status AS ENUM ('ATIVA', 'TRANCADA', 'CANCELADA');

-- Tabela usuario
CREATE TABLE usuario (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    nome VARCHAR(255) NOT NULL,
    email VARCHAR(255) NOT NULL UNIQUE,
    senha_hash VARCHAR(255) NOT NULL,
    role role_tipo NOT NULL,
    ativo BOOLEAN DEFAULT TRUE,
    data_criacao TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Tabela aluno
CREATE TABLE aluno (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    nome VARCHAR(255) NOT NULL,
    cpf VARCHAR(14) NOT NULL UNIQUE,
    data_nascimento DATE NOT NULL,
    responsavel VARCHAR(255),
    telefone VARCHAR(20),
    usuario_id UUID UNIQUE,
    data_criacao TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (usuario_id) REFERENCES usuario(id)
);

-- Tabela professor
CREATE TABLE professor (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    nome VARCHAR(255) NOT NULL,
    cpf VARCHAR(14) NOT NULL UNIQUE,
    especialidade VARCHAR(100),
    telefone VARCHAR(20),
    usuario_id UUID UNIQUE,
    data_criacao TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (usuario_id) REFERENCES usuario(id)
);

-- Tabela turma
CREATE TABLE turma (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    nome VARCHAR(100) NOT NULL,
    serie VARCHAR(50) NOT NULL,
    ano_letivo INTEGER NOT NULL,
    capacidade INTEGER NOT NULL DEFAULT 30,
    data_criacao TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Tabela turma_professor
CREATE TABLE turma_professor (
    turma_id UUID NOT NULL,
    professor_id UUID NOT NULL,
    PRIMARY KEY (turma_id, professor_id),
    FOREIGN KEY (turma_id) REFERENCES turma(id) ON DELETE CASCADE,
    FOREIGN KEY (professor_id) REFERENCES professor(id) ON DELETE CASCADE
);

-- Tabela matricula
CREATE TABLE matricula (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    aluno_id UUID NOT NULL,
    turma_id UUID NOT NULL,
    data_matricula DATE NOT NULL DEFAULT CURRENT_DATE,
    status matricula_status NOT NULL DEFAULT 'ATIVA',
    data_criacao TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (aluno_id) REFERENCES aluno(id) ON DELETE CASCADE,
    FOREIGN KEY (turma_id) REFERENCES turma(id) ON DELETE CASCADE,
    UNIQUE (aluno_id, turma_id)
);

-- Tabela nota
CREATE TABLE nota (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    matricula_id UUID NOT NULL,
    disciplina VARCHAR(100) NOT NULL,
    bimestre INTEGER NOT NULL CHECK (bimestre BETWEEN 1 AND 4),
    valor DECIMAL(4,2) NOT NULL CHECK (valor BETWEEN 0 AND 10),
    data_lancamento TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (matricula_id) REFERENCES matricula(id) ON DELETE CASCADE,
    UNIQUE (matricula_id, disciplina, bimestre)
);

-- Inserir usuário admin inicial
INSERT INTO usuario (nome, email, senha_hash, role) 
VALUES ('Admin', 'admin@edumanage.com', 'senha_temporaria', 'ADMIN');