CREATE DATABASE agendamento_escola;

-- 1) USUÁRIOS (login único para todos os perfis)
CREATE TABLE usuarios (
  id INT AUTO_INCREMENT PRIMARY KEY,
  nome VARCHAR(120) NOT NULL,
  email VARCHAR(150) NOT NULL UNIQUE,
  senha_hash VARCHAR(255) NOT NULL,
  perfil ENUM('aluno','monitor','professor','admin') NOT NULL
);

-- 2) TURMAS e ALUNOS
CREATE TABLE turmas (
  id INT AUTO_INCREMENT PRIMARY KEY,
  nome VARCHAR(50) NOT NULL,   -- ex: '2º A'
  ano YEAR NOT NULL,          -- ano letivo
  UNIQUE (nome, ano)
);

CREATE TABLE alunos (
  usuario_id INT PRIMARY KEY,
  matricula VARCHAR(30) NOT NULL UNIQUE,
  turma_id INT,

  FOREIGN KEY (usuario_id) REFERENCES usuarios(id),
  FOREIGN KEY (turma_id) REFERENCES turmas(id)
);

-- 3) ATENDENTES (monitores/bolsistas e professores)
CREATE TABLE atendentes (
  usuario_id INT PRIMARY KEY,
  tipo ENUM('monitor','professor') NOT NULL,
  bolsista BOOLEAN NOT NULL DEFAULT FALSE,

  FOREIGN KEY (usuario_id) REFERENCES usuarios(id)
);

-- 4) MATÉRIAS e quais matérias cada atendente domina
CREATE TABLE materias (
  id INT AUTO_INCREMENT PRIMARY KEY,
  nome VARCHAR(80) NOT NULL UNIQUE
);

CREATE TABLE atendente_materias (
  atendente_id INT NOT NULL,
  materia_id INT NOT NULL,

  PRIMARY KEY (atendente_id, materia_id),
  FOREIGN KEY (atendente_id) REFERENCES atendentes(usuario_id),
  FOREIGN KEY (materia_id) REFERENCES materias(id)
);

-- 5) LOCAIS (salas onde o atendimento acontece)
CREATE TABLE locais (
  id INT AUTO_INCREMENT PRIMARY KEY,
  nome VARCHAR(80) NOT NULL UNIQUE
);

-- 6) DISPONIBILIDADES (o horário aberto que o atendente cadastra)
CREATE TABLE disponibilidades (
  id INT AUTO_INCREMENT PRIMARY KEY,
  atendente_id INT NOT NULL,
  materia_id INT NOT NULL,
  local_id INT,
  data DATE NOT NULL,
  hora_inicio TIME NOT NULL,
  hora_fim TIME NOT NULL,
  vagas INT NOT NULL DEFAULT 10,
  status ENUM('aberta','cancelada','encerrada') NOT NULL DEFAULT 'aberta',

  FOREIGN KEY (atendente_id) REFERENCES atendentes(usuario_id),
  FOREIGN KEY (materia_id) REFERENCES materias(id),
  FOREIGN KEY (local_id) REFERENCES locais(id),
  UNIQUE (atendente_id, data, hora_inicio)
);

-- 7) AGENDAMENTOS (aluno confirma presença em uma disponibilidade)
CREATE TABLE agendamentos (
  id INT AUTO_INCREMENT PRIMARY KEY,
  disponibilidade_id INT NOT NULL,
  aluno_id INT NOT NULL,
  duvida VARCHAR(255),
  status ENUM('confirmado','cancelado','presente','faltou')
  NOT NULL DEFAULT 'confirmado',

  FOREIGN KEY (disponibilidade_id) REFERENCES disponibilidades(id),
  FOREIGN KEY (aluno_id) REFERENCES alunos(usuario_id),
  UNIQUE (disponibilidade_id, aluno_id)
);