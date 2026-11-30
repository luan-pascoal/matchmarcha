-- ============================================================
-- Match Marcha - Criação do banco de dados e carga inicial
-- ============================================================
CREATE DATABASE IF NOT EXISTS MatchMarcha
    CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

USE MatchMarcha;

SET NAMES utf8mb4;

-- ------------------------------------------------------------
-- CRIAÇÃO DAS TABELAS
-- ------------------------------------------------------------

CREATE TABLE IF NOT EXISTS Tb_Usuario (
    Usu_id           INT AUTO_INCREMENT PRIMARY KEY,
    Usu_nome         VARCHAR(255) NOT NULL,
    Usu_email        VARCHAR(255) NOT NULL UNIQUE,
    Usu_senha        VARCHAR(255) NOT NULL,
    Usu_cpf          VARCHAR(16)  NOT NULL UNIQUE,
    Usu_genero       CHAR(1)      NOT NULL,
    Usu_foto         VARCHAR(255) NOT NULL,
    Usu_datacriacao  TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    Usu_statusonline VARCHAR(16)  NOT NULL,
    Usu_ultimaonline TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS Tb_Cidade (
    Cid_id   INT AUTO_INCREMENT PRIMARY KEY,
    Cid_nome VARCHAR(128) NOT NULL,
    Cid_UF   CHAR(2)      NOT NULL
);

CREATE TABLE IF NOT EXISTS Tb_Marca (
    Mrc_id   INT AUTO_INCREMENT PRIMARY KEY,
    Mrc_nome VARCHAR(128) NOT NULL
);

CREATE TABLE IF NOT EXISTS Tb_Modelo (
    Mod_id      INT AUTO_INCREMENT PRIMARY KEY,
    Mod_nome    VARCHAR(128) NOT NULL,
    Mod_ano     INT          NOT NULL,
    Mod_marcaid INT          NOT NULL,
    CONSTRAINT fk_modelo_marca
        FOREIGN KEY (Mod_marcaid) REFERENCES Tb_Marca(Mrc_id)
);

CREATE TABLE IF NOT EXISTS Tb_Cor (
    Cor_id   INT AUTO_INCREMENT PRIMARY KEY,
    Cor_nome VARCHAR(128) NOT NULL
);

CREATE TABLE IF NOT EXISTS Tb_Periodo (
    Per_id   INT AUTO_INCREMENT PRIMARY KEY,
    Per_nome VARCHAR(10) NOT NULL
);

CREATE TABLE IF NOT EXISTS Tb_Instrutor (
    Ins_id        INT AUTO_INCREMENT PRIMARY KEY,
    Ins_usuarioid INT          NOT NULL,
    Ins_cnh       VARCHAR(16)  NOT NULL UNIQUE,
    Ins_aulapreco FLOAT        NOT NULL,
    Ins_aulatipo  CHAR(2)      NOT NULL,
    Ins_cidadeid  INT          NOT NULL,
    Ins_descricao VARCHAR(500) NULL,
    CONSTRAINT fk_instrutor_usuario
        FOREIGN KEY (Ins_usuarioid) REFERENCES Tb_Usuario(Usu_id)
        ON DELETE CASCADE,
    CONSTRAINT fk_instrutor_cidade
        FOREIGN KEY (Ins_cidadeid) REFERENCES Tb_Cidade(Cid_id)
);

CREATE TABLE IF NOT EXISTS Tb_InstrutorPeriodo (
    Inp_id          INT AUTO_INCREMENT PRIMARY KEY,
    Inp_instrutorid INT NOT NULL,
    Inp_periodoid   INT NOT NULL,
    CONSTRAINT fk_instrutorperiodo_instrutor
        FOREIGN KEY (Inp_instrutorid) REFERENCES Tb_Instrutor(Ins_id)
        ON DELETE CASCADE,
    CONSTRAINT fk_instrutorperiodo_periodo
        FOREIGN KEY (Inp_periodoid) REFERENCES Tb_Periodo(Per_id)
);

CREATE TABLE IF NOT EXISTS Tb_Contato (
    Ctt_id          INT AUTO_INCREMENT PRIMARY KEY,
    Ctt_datacriacao TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    Ctt_datadelete  TIMESTAMP NULL DEFAULT NULL,
    Ctt_usuarioid   INT       NOT NULL,
    Ctt_instrutorid INT       NOT NULL,
    CONSTRAINT fk_contato_usuario
        FOREIGN KEY (Ctt_usuarioid) REFERENCES Tb_Usuario(Usu_id)
        ON DELETE CASCADE,
    CONSTRAINT fk_contato_instrutor
        FOREIGN KEY (Ctt_instrutorid) REFERENCES Tb_Instrutor(Ins_id)
        ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS Tb_Mensagem (
    Msg_id              INT AUTO_INCREMENT PRIMARY KEY,
    Msg_texto           VARCHAR(1024) NULL DEFAULT NULL,
    Msg_remetente       VARCHAR(32)   NOT NULL,
    Msg_anexocaminho    VARCHAR(255)  NULL DEFAULT NULL,
    Msg_anexotipo       VARCHAR(16)   NULL DEFAULT NULL,
    Msg_datacriacao     TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    Msg_dataupdate      TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    Msg_datadelete      TIMESTAMP     NULL DEFAULT NULL,
    Msg_ocultoUsuario   TIMESTAMP     NULL DEFAULT NULL,
    Msg_ocultoInstrutor TIMESTAMP     NULL DEFAULT NULL,
    Msg_contatoid       INT           NOT NULL,
    CONSTRAINT fk_mensagem_contato
        FOREIGN KEY (Msg_contatoid) REFERENCES Tb_Contato(Ctt_id)
        ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS Tb_Aula (
    Au_id             INT AUTO_INCREMENT PRIMARY KEY,
    Au_data           DATE        NOT NULL,
    Au_horario_inicio TIME        NOT NULL,
    Au_horario_fim    TIME        NOT NULL,
    Au_categoria      VARCHAR(2)  NOT NULL,
    Au_cidadeid       INT         NOT NULL,
    Au_usuarioid      INT         NOT NULL,
    Au_instrutorid    INT         NOT NULL,
    Au_status         VARCHAR(16) NOT NULL DEFAULT 'AGENDADA',
    CONSTRAINT ck_aula_horario
        CHECK (Au_horario_fim > Au_horario_inicio),
    CONSTRAINT fk_aula_cidade
        FOREIGN KEY (Au_cidadeid) REFERENCES Tb_Cidade(Cid_id),
    CONSTRAINT fk_aula_usuario
        FOREIGN KEY (Au_usuarioid) REFERENCES Tb_Usuario(Usu_id)
        ON DELETE CASCADE,
    CONSTRAINT fk_aula_instrutor
        FOREIGN KEY (Au_instrutorid) REFERENCES Tb_Instrutor(Ins_id)
        ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS Tb_SolicitacaoAula (
    Slc_id          INT AUTO_INCREMENT PRIMARY KEY,
    Slc_categoria   VARCHAR(16) NOT NULL,
    Slc_periodo     VARCHAR(16) NOT NULL,
    Slc_cidadeid    INT         NOT NULL,
    Slc_status      VARCHAR(16) NOT NULL,
    Slc_usuarioid   INT         NOT NULL,
    Slc_instrutorid INT         NOT NULL,
    CONSTRAINT fk_solicitacao_usuario
        FOREIGN KEY (Slc_usuarioid) REFERENCES Tb_Usuario(Usu_id)
        ON DELETE CASCADE,
    CONSTRAINT fk_solicitacao_instrutor
        FOREIGN KEY (Slc_instrutorid) REFERENCES Tb_Instrutor(Ins_id)
        ON DELETE CASCADE,
    CONSTRAINT fk_solicitacao_cidade
        FOREIGN KEY (Slc_cidadeid) REFERENCES Tb_Cidade(Cid_id)
);

CREATE TABLE IF NOT EXISTS Tb_RedefinirSenha (
    Rdf_id            INT AUTO_INCREMENT PRIMARY KEY,
    Rdf_selector      VARCHAR(255) NOT NULL,
    Rdf_token         VARCHAR(255) NOT NULL,
    Rdf_dataexpiracao TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    Rdf_usuarioid     INT          NOT NULL,
    CONSTRAINT fk_redefinir_usuario
        FOREIGN KEY (Rdf_usuarioid) REFERENCES Tb_Usuario(Usu_id)
        ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS Tb_Veiculo (
    Vcl_id          INT AUTO_INCREMENT PRIMARY KEY,
    Vcl_cambio      VARCHAR(16) NOT NULL,
    Vcl_tipo        CHAR(1)     NOT NULL,
    Vcl_cilindrada  FLOAT,
    Vcl_pedalaux    CHAR(1)    NULL,
    Vcl_direcao     VARCHAR(32) NOT NULL,
    Vcl_corid       INT         NOT NULL,
    Vcl_modeloid    INT         NOT NULL,
    Vcl_instrutorid INT         NOT NULL,
    CONSTRAINT fk_veiculo_cor
        FOREIGN KEY (Vcl_corid) REFERENCES Tb_Cor(Cor_id),
    CONSTRAINT fk_veiculo_modelo
        FOREIGN KEY (Vcl_modeloid) REFERENCES Tb_Modelo(Mod_id),
    CONSTRAINT fk_veiculo_instrutor
        FOREIGN KEY (Vcl_instrutorid) REFERENCES Tb_Instrutor(Ins_id)
        ON DELETE CASCADE
);

-- ------------------------------------------------------------
-- DADOS INICIAIS
-- ------------------------------------------------------------

-- Períodos
INSERT INTO Tb_Periodo (Per_nome) VALUES
    ('Manhã'),
    ('Tarde'),
    ('Noite');

-- Cores
INSERT INTO Tb_Cor (Cor_nome) VALUES
    ('Amarelo'), ('Azul'), ('Bege'), ('Branco'), ('Bronze'), ('Cinza'),
    ('Dourado'), ('Indefinida'), ('Laranja'), ('Marrom'), ('Prata'),
    ('Preto'), ('Rosa'), ('Roxo'), ('Verde'), ('Vermelho'), ('Vinho');

-- Cidades (10 de exemplo; o sistema completo possui mais de 5.000)
INSERT INTO Tb_Cidade (Cid_nome, Cid_UF) VALUES
    ('Quixelô', 'CE'),
    ('Ibiraçu', 'ES'),
    ('Anhanguera', 'GO'),
    ('Presidente Dutra', 'MA'),
    ('Pirpirituba', 'PB'),
    ('Encanto', 'RN'),
    ('Independência', 'RS'),
    ('Barra dos Coqueiros', 'SE'),
    ('Jundiaí', 'SP'),
    ('Maurilândia do Tocantins', 'TO');


-- Match Marcha - instrutores de demonstração (dados fictícios)
-- Rodar UMA vez, depois do script de criação do banco. Senha de todos: Senha@123

USE MatchMarcha;
SET NAMES utf8mb4;

START TRANSACTION;

-- 1. Max Verstappen
INSERT INTO Tb_Usuario (Usu_nome, Usu_email, Usu_senha, Usu_cpf, Usu_genero, Usu_foto, Usu_datacriacao, Usu_statusonline, Usu_ultimaonline) VALUES
('Max Verstappen', 'MaxVerstappen@email.com', '$2y$10$Rf2B2x4D7nECvJQts9z8L./pcHeKn3MpANsIgtM4HbS1y3x0WeG1m', '51884472907', 'M', '6b0a3d40b91dd_MaxVerstappen.jpg', '2024-06-19 08:02:00', 'online', '2024-06-19 08:02:00');
SET @usuario = LAST_INSERT_ID();
INSERT INTO Tb_Instrutor (Ins_usuarioid, Ins_cnh, Ins_aulapreco, Ins_aulatipo, Ins_cidadeid, Ins_descricao) VALUES
(@usuario, '40557616987', 140, 'A', (SELECT Cid_id FROM Tb_Cidade WHERE Cid_nome = 'Maurilândia do Tocantins' AND Cid_UF = 'TO' LIMIT 1), 'Preparação para o exame prático, com revisão de percurso e baliza.');
SET @instrutor = LAST_INSERT_ID();
INSERT INTO Tb_InstrutorPeriodo (Inp_instrutorid, Inp_periodoid)
SELECT @instrutor, Per_id FROM Tb_Periodo WHERE Per_nome IN ('Manhã', 'Tarde', 'Noite');

-- 2. Isack Hadjar
INSERT INTO Tb_Usuario (Usu_nome, Usu_email, Usu_senha, Usu_cpf, Usu_genero, Usu_foto, Usu_datacriacao, Usu_statusonline, Usu_ultimaonline) VALUES
('Isack Hadjar', 'IsackHadjar@email.com', '$2y$10$Semn20BI/6xdUM0i56tEIO49a6b1YqftJmxvI.ukfIeXmjQFiT9gm', '78809320891', 'M', '6b0a3d41ed1d9_IsackHadjar.jpg', '2026-03-11 16:54:00', 'online', '2026-03-11 16:54:00');
SET @usuario = LAST_INSERT_ID();
INSERT INTO Tb_Instrutor (Ins_usuarioid, Ins_cnh, Ins_aulapreco, Ins_aulatipo, Ins_cidadeid, Ins_descricao) VALUES
(@usuario, '19672731778', 170, 'A', (SELECT Cid_id FROM Tb_Cidade WHERE Cid_nome = 'Presidente Dutra' AND Cid_UF = 'MA' LIMIT 1), 'Aulas para quem já tem habilitação e deseja perder o medo de dirigir.');
SET @instrutor = LAST_INSERT_ID();
INSERT INTO Tb_InstrutorPeriodo (Inp_instrutorid, Inp_periodoid)
SELECT @instrutor, Per_id FROM Tb_Periodo WHERE Per_nome IN ('Tarde', 'Noite');

-- 3. Lando Norris
INSERT INTO Tb_Usuario (Usu_nome, Usu_email, Usu_senha, Usu_cpf, Usu_genero, Usu_foto, Usu_datacriacao, Usu_statusonline, Usu_ultimaonline) VALUES
('Lando Norris', 'LandoNorris@email.com', '$2y$10$dPnXO8B6ERxNwHowkE.7veAbUIbCs6me4ktWz0wfxuU2oDMbGB37y', '34400297861', 'M', '6b0a3d426edd7_LandoNorris.jpg', '2024-07-26 02:06:00', 'online', '2024-07-26 02:06:00');
SET @usuario = LAST_INSERT_ID();
INSERT INTO Tb_Instrutor (Ins_usuarioid, Ins_cnh, Ins_aulapreco, Ins_aulatipo, Ins_cidadeid, Ins_descricao) VALUES
(@usuario, '75347787680', 130, 'AB', (SELECT Cid_id FROM Tb_Cidade WHERE Cid_nome = 'Encanto' AND Cid_UF = 'RN' LIMIT 1), 'Preparação para o exame prático, com revisão de percurso e baliza.');
SET @instrutor = LAST_INSERT_ID();
INSERT INTO Tb_InstrutorPeriodo (Inp_instrutorid, Inp_periodoid)
SELECT @instrutor, Per_id FROM Tb_Periodo WHERE Per_nome IN ('Tarde');

-- 4. Oscar Piastri
INSERT INTO Tb_Usuario (Usu_nome, Usu_email, Usu_senha, Usu_cpf, Usu_genero, Usu_foto, Usu_datacriacao, Usu_statusonline, Usu_ultimaonline) VALUES
('Oscar Piastri', 'OscarPiastri@email.com', '$2y$10$Dm12QtfU.IwV1t.Elcl0Ee/P2cnjsCYbBmWKWKf5rQNJ3z7JAneEW', '72671475187', 'M', '6b0a3d434242c_OscarPiastri.jpg', '2025-03-10 05:13:00', 'online', '2025-03-10 05:13:00');
SET @usuario = LAST_INSERT_ID();
INSERT INTO Tb_Instrutor (Ins_usuarioid, Ins_cnh, Ins_aulapreco, Ins_aulatipo, Ins_cidadeid, Ins_descricao) VALUES
(@usuario, '36270107981', 70, 'B', (SELECT Cid_id FROM Tb_Cidade WHERE Cid_nome = 'Presidente Dutra' AND Cid_UF = 'MA' LIMIT 1), 'Treino de direção em vias urbanas, rotatórias e estacionamento.');
SET @instrutor = LAST_INSERT_ID();
INSERT INTO Tb_InstrutorPeriodo (Inp_instrutorid, Inp_periodoid)
SELECT @instrutor, Per_id FROM Tb_Periodo WHERE Per_nome IN ('Noite');

-- 5. Charles Leclerc
INSERT INTO Tb_Usuario (Usu_nome, Usu_email, Usu_senha, Usu_cpf, Usu_genero, Usu_foto, Usu_datacriacao, Usu_statusonline, Usu_ultimaonline) VALUES
('Charles Leclerc', 'CharlesLeclerc@email.com', '$2y$10$/yxedWN0kYvkzIFjfxc9G.haSV7aE1Ib6ixhdevU.klQriHroCLUG', '52059972817', 'M', '6b0a3d44ab215_CharlesLeclerc.jpg', '2024-09-12 16:00:00', 'online', '2024-09-12 16:00:00');
SET @usuario = LAST_INSERT_ID();
INSERT INTO Tb_Instrutor (Ins_usuarioid, Ins_cnh, Ins_aulapreco, Ins_aulatipo, Ins_cidadeid, Ins_descricao) VALUES
(@usuario, '37929841622', 140, 'AB', (SELECT Cid_id FROM Tb_Cidade WHERE Cid_nome = 'Ibiraçu' AND Cid_UF = 'ES' LIMIT 1), 'Aulas para quem já tem habilitação e deseja perder o medo de dirigir.');
SET @instrutor = LAST_INSERT_ID();
INSERT INTO Tb_InstrutorPeriodo (Inp_instrutorid, Inp_periodoid)
SELECT @instrutor, Per_id FROM Tb_Periodo WHERE Per_nome IN ('Manhã', 'Tarde', 'Noite');

-- 6. Lewis Hamilton
INSERT INTO Tb_Usuario (Usu_nome, Usu_email, Usu_senha, Usu_cpf, Usu_genero, Usu_foto, Usu_datacriacao, Usu_statusonline, Usu_ultimaonline) VALUES
('Lewis Hamilton', 'LewisHamilton@email.com', '$2y$10$1CwlIR7Jq/.BfZjI6QLCked6sUl04HASknd9iyuKrfcR0JZra9oyy', '16105500807', 'M', '6b0a3d45039e2_LewisHamilton.jpg', '2026-06-19 15:50:00', 'online', '2026-06-19 15:50:00');
SET @usuario = LAST_INSERT_ID();
INSERT INTO Tb_Instrutor (Ins_usuarioid, Ins_cnh, Ins_aulapreco, Ins_aulatipo, Ins_cidadeid, Ins_descricao) VALUES
(@usuario, '75475177992', 120, 'B', (SELECT Cid_id FROM Tb_Cidade WHERE Cid_nome = 'Jundiaí' AND Cid_UF = 'SP' LIMIT 1), 'Aulas práticas com foco em segurança no trânsito e confiança ao volante.');
SET @instrutor = LAST_INSERT_ID();
INSERT INTO Tb_InstrutorPeriodo (Inp_instrutorid, Inp_periodoid)
SELECT @instrutor, Per_id FROM Tb_Periodo WHERE Per_nome IN ('Manhã', 'Tarde');

-- 7. George Russell
INSERT INTO Tb_Usuario (Usu_nome, Usu_email, Usu_senha, Usu_cpf, Usu_genero, Usu_foto, Usu_datacriacao, Usu_statusonline, Usu_ultimaonline) VALUES
('George Russell', 'GeorgeRussell@email.com', '$2y$10$VFT/CPBdPucu6afbCwzGyuVZv8XRtPzyOtn9BUe/1v5im.kNdqhGG', '60320807304', 'M', '6b0a3d468c1f6_GeorgeRussell.jpg', '2025-09-14 17:49:00', 'online', '2025-09-14 17:49:00');
SET @usuario = LAST_INSERT_ID();
INSERT INTO Tb_Instrutor (Ins_usuarioid, Ins_cnh, Ins_aulapreco, Ins_aulatipo, Ins_cidadeid, Ins_descricao) VALUES
(@usuario, '70283822264', 70, 'A', (SELECT Cid_id FROM Tb_Cidade WHERE Cid_nome = 'Anhanguera' AND Cid_UF = 'GO' LIMIT 1), 'Aulas para iniciantes, com treino de embreagem, baliza e controle do veículo.');
SET @instrutor = LAST_INSERT_ID();
INSERT INTO Tb_InstrutorPeriodo (Inp_instrutorid, Inp_periodoid)
SELECT @instrutor, Per_id FROM Tb_Periodo WHERE Per_nome IN ('Manhã', 'Tarde', 'Noite');

-- 8. Kimi Antonelli
INSERT INTO Tb_Usuario (Usu_nome, Usu_email, Usu_senha, Usu_cpf, Usu_genero, Usu_foto, Usu_datacriacao, Usu_statusonline, Usu_ultimaonline) VALUES
('Kimi Antonelli', 'KimiAntonelli@email.com', '$2y$10$fkGY3LfSRRxFX9tuWgJQjuNLvIeE3T.6agW9Szxxt/r0u6rJ/OeKW', '77647258702', 'M', '6b0a3d4743710_KimiAntonelli.jpg', '2025-02-01 00:44:00', 'online', '2025-02-01 00:44:00');
SET @usuario = LAST_INSERT_ID();
INSERT INTO Tb_Instrutor (Ins_usuarioid, Ins_cnh, Ins_aulapreco, Ins_aulatipo, Ins_cidadeid, Ins_descricao) VALUES
(@usuario, '71884133017', 140, 'A', (SELECT Cid_id FROM Tb_Cidade WHERE Cid_nome = 'Jundiaí' AND Cid_UF = 'SP' LIMIT 1), 'Aulas para iniciantes, com treino de embreagem, baliza e controle do veículo.');
SET @instrutor = LAST_INSERT_ID();
INSERT INTO Tb_InstrutorPeriodo (Inp_instrutorid, Inp_periodoid)
SELECT @instrutor, Per_id FROM Tb_Periodo WHERE Per_nome IN ('Manhã', 'Tarde');

-- 9. Alex Albon
INSERT INTO Tb_Usuario (Usu_nome, Usu_email, Usu_senha, Usu_cpf, Usu_genero, Usu_foto, Usu_datacriacao, Usu_statusonline, Usu_ultimaonline) VALUES
('Alex Albon', 'AlexAlbon@email.com', '$2y$10$D7/.yeO3RjbIoAahS2hdwO2xA7QTi/CVuk.lUk6uljYolZEyU7.eO', '89831948980', 'M', '6b0a3d485a091_AlexAlbon.jpg', '2026-06-02 08:23:00', 'online', '2026-06-02 08:23:00');
SET @usuario = LAST_INSERT_ID();
INSERT INTO Tb_Instrutor (Ins_usuarioid, Ins_cnh, Ins_aulapreco, Ins_aulatipo, Ins_cidadeid, Ins_descricao) VALUES
(@usuario, '39494821416', 110, 'B', (SELECT Cid_id FROM Tb_Cidade WHERE Cid_nome = 'Jundiaí' AND Cid_UF = 'SP' LIMIT 1), 'Preparação para o exame prático, com revisão de percurso e baliza.');
SET @instrutor = LAST_INSERT_ID();
INSERT INTO Tb_InstrutorPeriodo (Inp_instrutorid, Inp_periodoid)
SELECT @instrutor, Per_id FROM Tb_Periodo WHERE Per_nome IN ('Manhã', 'Noite');

-- 10. Carlos Sainz
INSERT INTO Tb_Usuario (Usu_nome, Usu_email, Usu_senha, Usu_cpf, Usu_genero, Usu_foto, Usu_datacriacao, Usu_statusonline, Usu_ultimaonline) VALUES
('Carlos Sainz', 'CarlosSainz@email.com', '$2y$10$JqY3zH42ndKGxxtwta8kO.BZufBgo4DSp05EcIQqkRK67/zwjD3gy', '49145244146', 'M', '6b0a3d495044d_CarlosSainz.jpg', '2026-08-19 16:51:00', 'online', '2026-08-19 16:51:00');
SET @usuario = LAST_INSERT_ID();
INSERT INTO Tb_Instrutor (Ins_usuarioid, Ins_cnh, Ins_aulapreco, Ins_aulatipo, Ins_cidadeid, Ins_descricao) VALUES
(@usuario, '06460013041', 110, 'AB', (SELECT Cid_id FROM Tb_Cidade WHERE Cid_nome = 'Pirpirituba' AND Cid_UF = 'PB' LIMIT 1), 'Treino de direção em vias urbanas, rotatórias e estacionamento.');
SET @instrutor = LAST_INSERT_ID();
INSERT INTO Tb_InstrutorPeriodo (Inp_instrutorid, Inp_periodoid)
SELECT @instrutor, Per_id FROM Tb_Periodo WHERE Per_nome IN ('Manhã', 'Tarde', 'Noite');

-- 11. Liam Lawson
INSERT INTO Tb_Usuario (Usu_nome, Usu_email, Usu_senha, Usu_cpf, Usu_genero, Usu_foto, Usu_datacriacao, Usu_statusonline, Usu_ultimaonline) VALUES
('Liam Lawson', 'LiamLawson@email.com', '$2y$10$ntKsxpfjnEO9szNPO39LFeiWLw7a6wy7aik6S0LrQufAJ1tE9ed9W', '39761584615', 'M', '6b0a3d4a9b97d_LiamLawson.jpg', '2026-01-01 16:01:00', 'online', '2026-01-01 16:01:00');
SET @usuario = LAST_INSERT_ID();
INSERT INTO Tb_Instrutor (Ins_usuarioid, Ins_cnh, Ins_aulapreco, Ins_aulatipo, Ins_cidadeid, Ins_descricao) VALUES
(@usuario, '45060454146', 140, 'B', (SELECT Cid_id FROM Tb_Cidade WHERE Cid_nome = 'Jundiaí' AND Cid_UF = 'SP' LIMIT 1), 'Aulas práticas com foco em segurança no trânsito e confiança ao volante.');
SET @instrutor = LAST_INSERT_ID();
INSERT INTO Tb_InstrutorPeriodo (Inp_instrutorid, Inp_periodoid)
SELECT @instrutor, Per_id FROM Tb_Periodo WHERE Per_nome IN ('Manhã', 'Noite');

-- 12. Arvid Lindblad
INSERT INTO Tb_Usuario (Usu_nome, Usu_email, Usu_senha, Usu_cpf, Usu_genero, Usu_foto, Usu_datacriacao, Usu_statusonline, Usu_ultimaonline) VALUES
('Arvid Lindblad', 'ArvidLindblad@email.com', '$2y$10$yoevpvT2LFusdAbDjW7mM.dBHxI21.dCKV2ostSrdpCbCpja5.EMe', '91102859460', 'M', '6b0a3d4b2980f_ArvidLindblad.jpg', '2024-09-22 07:44:00', 'online', '2024-09-22 07:44:00');
SET @usuario = LAST_INSERT_ID();
INSERT INTO Tb_Instrutor (Ins_usuarioid, Ins_cnh, Ins_aulapreco, Ins_aulatipo, Ins_cidadeid, Ins_descricao) VALUES
(@usuario, '06925666363', 140, 'B', (SELECT Cid_id FROM Tb_Cidade WHERE Cid_nome = 'Jundiaí' AND Cid_UF = 'SP' LIMIT 1), 'Preparação para o exame prático, com revisão de percurso e baliza.');
SET @instrutor = LAST_INSERT_ID();
INSERT INTO Tb_InstrutorPeriodo (Inp_instrutorid, Inp_periodoid)
SELECT @instrutor, Per_id FROM Tb_Periodo WHERE Per_nome IN ('Noite');

-- 13. Lance Stroll
INSERT INTO Tb_Usuario (Usu_nome, Usu_email, Usu_senha, Usu_cpf, Usu_genero, Usu_foto, Usu_datacriacao, Usu_statusonline, Usu_ultimaonline) VALUES
('Lance Stroll', 'LanceStroll@email.com', '$2y$10$YwUL01NjDUyQ10iPZGV4k.g.Clo7mj68ndLdjPLPhFvp4CBr8IHR2', '86423004854', 'M', '6b0a3d4caf0a6_LanceStroll.jpg', '2024-08-07 02:57:00', 'online', '2024-08-07 02:57:00');
SET @usuario = LAST_INSERT_ID();
INSERT INTO Tb_Instrutor (Ins_usuarioid, Ins_cnh, Ins_aulapreco, Ins_aulatipo, Ins_cidadeid, Ins_descricao) VALUES
(@usuario, '76452912808', 170, 'AB', (SELECT Cid_id FROM Tb_Cidade WHERE Cid_nome = 'Jundiaí' AND Cid_UF = 'SP' LIMIT 1), 'Aulas para iniciantes, com treino de embreagem, baliza e controle do veículo.');
SET @instrutor = LAST_INSERT_ID();
INSERT INTO Tb_InstrutorPeriodo (Inp_instrutorid, Inp_periodoid)
SELECT @instrutor, Per_id FROM Tb_Periodo WHERE Per_nome IN ('Manhã', 'Noite');

-- 14. Fernando Alonso
INSERT INTO Tb_Usuario (Usu_nome, Usu_email, Usu_senha, Usu_cpf, Usu_genero, Usu_foto, Usu_datacriacao, Usu_statusonline, Usu_ultimaonline) VALUES
('Fernando Alonso', 'FernandoAlonso@email.com', '$2y$10$o4MI4M/XzUXkzFPM.t1utOqym/gIvXe372Bw2EXY3QHf.Lan5wpjm', '03826538404', 'M', '6b0a3d4d7875a_FernandoAlonso.jpg', '2026-06-14 14:34:00', 'online', '2026-06-14 14:34:00');
SET @usuario = LAST_INSERT_ID();
INSERT INTO Tb_Instrutor (Ins_usuarioid, Ins_cnh, Ins_aulapreco, Ins_aulatipo, Ins_cidadeid, Ins_descricao) VALUES
(@usuario, '53557787943', 80, 'A', (SELECT Cid_id FROM Tb_Cidade WHERE Cid_nome = 'Ibiraçu' AND Cid_UF = 'ES' LIMIT 1), 'Aulas práticas com foco em segurança no trânsito e confiança ao volante.');
SET @instrutor = LAST_INSERT_ID();
INSERT INTO Tb_InstrutorPeriodo (Inp_instrutorid, Inp_periodoid)
SELECT @instrutor, Per_id FROM Tb_Periodo WHERE Per_nome IN ('Manhã', 'Tarde', 'Noite');

-- 15. Esteban Ocon
INSERT INTO Tb_Usuario (Usu_nome, Usu_email, Usu_senha, Usu_cpf, Usu_genero, Usu_foto, Usu_datacriacao, Usu_statusonline, Usu_ultimaonline) VALUES
('Esteban Ocon', 'EstebanOcon@email.com', '$2y$10$U2DgAlTaHwevd2qVt/fhj.I/yL6KeHnA.iEt91rbhkAhqqZ79alM.', '21458421015', 'M', '6b0a3d4ea39d2_EstebanOcon.jpg', '2025-06-22 08:26:00', 'online', '2025-06-22 08:26:00');
SET @usuario = LAST_INSERT_ID();
INSERT INTO Tb_Instrutor (Ins_usuarioid, Ins_cnh, Ins_aulapreco, Ins_aulatipo, Ins_cidadeid, Ins_descricao) VALUES
(@usuario, '83949066882', 80, 'B', (SELECT Cid_id FROM Tb_Cidade WHERE Cid_nome = 'Jundiaí' AND Cid_UF = 'SP' LIMIT 1), 'Aulas práticas com foco em segurança no trânsito e confiança ao volante.');
SET @instrutor = LAST_INSERT_ID();
INSERT INTO Tb_InstrutorPeriodo (Inp_instrutorid, Inp_periodoid)
SELECT @instrutor, Per_id FROM Tb_Periodo WHERE Per_nome IN ('Manhã', 'Tarde', 'Noite');

-- 16. Oliver Bearman
INSERT INTO Tb_Usuario (Usu_nome, Usu_email, Usu_senha, Usu_cpf, Usu_genero, Usu_foto, Usu_datacriacao, Usu_statusonline, Usu_ultimaonline) VALUES
('Oliver Bearman', 'OliverBearman@email.com', '$2y$10$0eyGV.EANZ4X2sGNDwl9d.e4bhewIFX2OkNxZFAITQz6vlnxl1dSO', '93244845240', 'M', '6b0a3d4fbcc1a_OliverBearman.jpg', '2026-05-25 01:16:00', 'online', '2026-05-25 01:16:00');
SET @usuario = LAST_INSERT_ID();
INSERT INTO Tb_Instrutor (Ins_usuarioid, Ins_cnh, Ins_aulapreco, Ins_aulatipo, Ins_cidadeid, Ins_descricao) VALUES
(@usuario, '63097658280', 80, 'B', (SELECT Cid_id FROM Tb_Cidade WHERE Cid_nome = 'Jundiaí' AND Cid_UF = 'SP' LIMIT 1), 'Preparação para o exame prático, com revisão de percurso e baliza.');
SET @instrutor = LAST_INSERT_ID();
INSERT INTO Tb_InstrutorPeriodo (Inp_instrutorid, Inp_periodoid)
SELECT @instrutor, Per_id FROM Tb_Periodo WHERE Per_nome IN ('Manhã');

-- 17. Nico Hülkenberg
INSERT INTO Tb_Usuario (Usu_nome, Usu_email, Usu_senha, Usu_cpf, Usu_genero, Usu_foto, Usu_datacriacao, Usu_statusonline, Usu_ultimaonline) VALUES
('Nico Hülkenberg', 'NicoHulkenberg@email.com', '$2y$10$FQGcaVsCnjls0I4p.DfWH.XNlv8nz1fm2H.LnSSHtsFq4MfBxOsO.', '05154382943', 'M', '6b0a3d50aaee9_NicoHulkenberg.jpg', '2026-01-19 13:54:00', 'online', '2026-01-19 13:54:00');
SET @usuario = LAST_INSERT_ID();
INSERT INTO Tb_Instrutor (Ins_usuarioid, Ins_cnh, Ins_aulapreco, Ins_aulatipo, Ins_cidadeid, Ins_descricao) VALUES
(@usuario, '93215711649', 110, 'B', (SELECT Cid_id FROM Tb_Cidade WHERE Cid_nome = 'Jundiaí' AND Cid_UF = 'SP' LIMIT 1), 'Treino de direção em vias urbanas, rotatórias e estacionamento.');
SET @instrutor = LAST_INSERT_ID();
INSERT INTO Tb_InstrutorPeriodo (Inp_instrutorid, Inp_periodoid)
SELECT @instrutor, Per_id FROM Tb_Periodo WHERE Per_nome IN ('Manhã', 'Tarde', 'Noite');

-- 18. Gabriel Bortoleto
INSERT INTO Tb_Usuario (Usu_nome, Usu_email, Usu_senha, Usu_cpf, Usu_genero, Usu_foto, Usu_datacriacao, Usu_statusonline, Usu_ultimaonline) VALUES
('Gabriel Bortoleto', 'GabrielBortoleto@email.com', '$2y$10$v1.a.olGkf.SX5XEQnPEp.h58Z2fzq4nup4Cg3ROZsxu3KHjx7FHa', '79511174479', 'M', '6b0a3d51aefc1_GabrielBortoleto.jpg', '2026-05-28 05:18:00', 'online', '2026-05-28 05:18:00');
SET @usuario = LAST_INSERT_ID();
INSERT INTO Tb_Instrutor (Ins_usuarioid, Ins_cnh, Ins_aulapreco, Ins_aulatipo, Ins_cidadeid, Ins_descricao) VALUES
(@usuario, '32568855765', 90, 'A', (SELECT Cid_id FROM Tb_Cidade WHERE Cid_nome = 'Jundiaí' AND Cid_UF = 'SP' LIMIT 1), 'Preparação para o exame prático, com revisão de percurso e baliza.');
SET @instrutor = LAST_INSERT_ID();
INSERT INTO Tb_InstrutorPeriodo (Inp_instrutorid, Inp_periodoid)
SELECT @instrutor, Per_id FROM Tb_Periodo WHERE Per_nome IN ('Tarde', 'Noite');

-- 19. Pierre Gasly
INSERT INTO Tb_Usuario (Usu_nome, Usu_email, Usu_senha, Usu_cpf, Usu_genero, Usu_foto, Usu_datacriacao, Usu_statusonline, Usu_ultimaonline) VALUES
('Pierre Gasly', 'PierreGasly@email.com', '$2y$10$kIMH/bSQ4X1BqM1Ch.S6sutLbsraWop63oqq9oZcyl4ryg0Unagsi', '32792645105', 'M', '6b0a3d5261b25_PierreGasly.jpg', '2024-09-25 07:48:00', 'online', '2024-09-25 07:48:00');
SET @usuario = LAST_INSERT_ID();
INSERT INTO Tb_Instrutor (Ins_usuarioid, Ins_cnh, Ins_aulapreco, Ins_aulatipo, Ins_cidadeid, Ins_descricao) VALUES
(@usuario, '54742843528', 100, 'AB', (SELECT Cid_id FROM Tb_Cidade WHERE Cid_nome = 'Independência' AND Cid_UF = 'RS' LIMIT 1), 'Aulas práticas com foco em segurança no trânsito e confiança ao volante.');
SET @instrutor = LAST_INSERT_ID();
INSERT INTO Tb_InstrutorPeriodo (Inp_instrutorid, Inp_periodoid)
SELECT @instrutor, Per_id FROM Tb_Periodo WHERE Per_nome IN ('Manhã', 'Tarde', 'Noite');

-- 20. Franco Colapinto
INSERT INTO Tb_Usuario (Usu_nome, Usu_email, Usu_senha, Usu_cpf, Usu_genero, Usu_foto, Usu_datacriacao, Usu_statusonline, Usu_ultimaonline) VALUES
('Franco Colapinto', 'FrancoColapinto@email.com', '$2y$10$2cU7/6PND6aM.3J/51x8QuYfrAqdeIyXrYOJVSCnck3QDn8gA7sze', '56517883606', 'M', '6b0a3d538cbb6_FrancoColapinto.jpg', '2025-04-10 14:01:00', 'online', '2025-04-10 14:01:00');
SET @usuario = LAST_INSERT_ID();
INSERT INTO Tb_Instrutor (Ins_usuarioid, Ins_cnh, Ins_aulapreco, Ins_aulatipo, Ins_cidadeid, Ins_descricao) VALUES
(@usuario, '55062048425', 130, 'A', (SELECT Cid_id FROM Tb_Cidade WHERE Cid_nome = 'Barra dos Coqueiros' AND Cid_UF = 'SE' LIMIT 1), 'Aulas para iniciantes, com treino de embreagem, baliza e controle do veículo.');
SET @instrutor = LAST_INSERT_ID();
INSERT INTO Tb_InstrutorPeriodo (Inp_instrutorid, Inp_periodoid)
SELECT @instrutor, Per_id FROM Tb_Periodo WHERE Per_nome IN ('Manhã', 'Tarde', 'Noite');

-- 21. Sergio Pérez
INSERT INTO Tb_Usuario (Usu_nome, Usu_email, Usu_senha, Usu_cpf, Usu_genero, Usu_foto, Usu_datacriacao, Usu_statusonline, Usu_ultimaonline) VALUES
('Sergio Pérez', 'SergioPerez@email.com', '$2y$10$Slae8NyRddSy5Kn6as820OPQIbeqv5w2O8cWg3D7jDJxCmLAPT3iS', '14503784986', 'M', '6b0a3d54a2e29_SergioPerez.jpg', '2026-04-26 15:19:00', 'online', '2026-04-26 15:19:00');
SET @usuario = LAST_INSERT_ID();
INSERT INTO Tb_Instrutor (Ins_usuarioid, Ins_cnh, Ins_aulapreco, Ins_aulatipo, Ins_cidadeid, Ins_descricao) VALUES
(@usuario, '51838012537', 100, 'B', (SELECT Cid_id FROM Tb_Cidade WHERE Cid_nome = 'Quixelô' AND Cid_UF = 'CE' LIMIT 1), 'Aulas para quem já tem habilitação e deseja perder o medo de dirigir.');
SET @instrutor = LAST_INSERT_ID();
INSERT INTO Tb_InstrutorPeriodo (Inp_instrutorid, Inp_periodoid)
SELECT @instrutor, Per_id FROM Tb_Periodo WHERE Per_nome IN ('Noite');

-- 22. Valtteri Bottas
INSERT INTO Tb_Usuario (Usu_nome, Usu_email, Usu_senha, Usu_cpf, Usu_genero, Usu_foto, Usu_datacriacao, Usu_statusonline, Usu_ultimaonline) VALUES
('Valtteri Bottas', 'ValtteriBottas@email.com', '$2y$10$lN2tYUXONNTMpG7Urdo6J.BqZh917e6U3aGlRra3ocJ2RNUTjyxP2', '89821046070', 'M', '6b0a3d55b63a6_ValtteriBottas.jpg', '2026-03-07 19:20:00', 'online', '2026-03-07 19:20:00');
SET @usuario = LAST_INSERT_ID();
INSERT INTO Tb_Instrutor (Ins_usuarioid, Ins_cnh, Ins_aulapreco, Ins_aulatipo, Ins_cidadeid, Ins_descricao) VALUES
(@usuario, '28837555597', 100, 'AB', (SELECT Cid_id FROM Tb_Cidade WHERE Cid_nome = 'Maurilândia do Tocantins' AND Cid_UF = 'TO' LIMIT 1), 'Aulas para quem já tem habilitação e deseja perder o medo de dirigir.');
SET @instrutor = LAST_INSERT_ID();
INSERT INTO Tb_InstrutorPeriodo (Inp_instrutorid, Inp_periodoid)
SELECT @instrutor, Per_id FROM Tb_Periodo WHERE Per_nome IN ('Noite');

-- 23. Rafael Câmara
INSERT INTO Tb_Usuario (Usu_nome, Usu_email, Usu_senha, Usu_cpf, Usu_genero, Usu_foto, Usu_datacriacao, Usu_statusonline, Usu_ultimaonline) VALUES
('Rafael Câmara', 'RafaelCamara@email.com', '$2y$10$i3g/YKMS/vQbqNztz.D4C.WamqQB9vCrI1BMdNjw8hoXWBDDS1Jpu', '07547354866', 'M', '6b0a3d56221ba_RafaelCamara.jpg', '2025-03-03 08:55:00', 'online', '2025-03-03 08:55:00');
SET @usuario = LAST_INSERT_ID();
INSERT INTO Tb_Instrutor (Ins_usuarioid, Ins_cnh, Ins_aulapreco, Ins_aulatipo, Ins_cidadeid, Ins_descricao) VALUES
(@usuario, '64390618847', 130, 'AB', (SELECT Cid_id FROM Tb_Cidade WHERE Cid_nome = 'Anhanguera' AND Cid_UF = 'GO' LIMIT 1), 'Treino de direção em vias urbanas, rotatórias e estacionamento.');
SET @instrutor = LAST_INSERT_ID();
INSERT INTO Tb_InstrutorPeriodo (Inp_instrutorid, Inp_periodoid)
SELECT @instrutor, Per_id FROM Tb_Periodo WHERE Per_nome IN ('Tarde', 'Noite');

-- 24. Yuki Tsunoda
INSERT INTO Tb_Usuario (Usu_nome, Usu_email, Usu_senha, Usu_cpf, Usu_genero, Usu_foto, Usu_datacriacao, Usu_statusonline, Usu_ultimaonline) VALUES
('Yuki Tsunoda', 'YukiTsunoda@email.com', '$2y$10$MJ2mJ98pu0cTGnx5rQZhzulbhSUe2pGfccCXbmjz.WJt1VKuQQquS', '18248861953', 'M', '6b0a3d572e608_YukiTsunoda.png', '2024-09-05 02:46:00', 'online', '2024-09-05 02:46:00');
SET @usuario = LAST_INSERT_ID();
INSERT INTO Tb_Instrutor (Ins_usuarioid, Ins_cnh, Ins_aulapreco, Ins_aulatipo, Ins_cidadeid, Ins_descricao) VALUES
(@usuario, '30733688283', 80, 'A', (SELECT Cid_id FROM Tb_Cidade WHERE Cid_nome = 'Jundiaí' AND Cid_UF = 'SP' LIMIT 1), 'Preparação para o exame prático, com revisão de percurso e baliza.');
SET @instrutor = LAST_INSERT_ID();
INSERT INTO Tb_InstrutorPeriodo (Inp_instrutorid, Inp_periodoid)
SELECT @instrutor, Per_id FROM Tb_Periodo WHERE Per_nome IN ('Tarde', 'Noite');

-- 25. Aurelia Nobels
INSERT INTO Tb_Usuario (Usu_nome, Usu_email, Usu_senha, Usu_cpf, Usu_genero, Usu_foto, Usu_datacriacao, Usu_statusonline, Usu_ultimaonline) VALUES
('Aurelia Nobels', 'AureliaNobels@email.com', '$2y$10$K1.ImOg/4GLwRr0bEFQbQuW88TaJbnSsH/nL86zU0Y7xxaeis0khS', '83298222909', 'F', '6b0a3d589d802_AureliaNobels.jpg', '2026-06-05 05:38:00', 'online', '2026-06-05 05:38:00');
SET @usuario = LAST_INSERT_ID();
INSERT INTO Tb_Instrutor (Ins_usuarioid, Ins_cnh, Ins_aulapreco, Ins_aulatipo, Ins_cidadeid, Ins_descricao) VALUES
(@usuario, '00442248527', 80, 'B', (SELECT Cid_id FROM Tb_Cidade WHERE Cid_nome = 'Independência' AND Cid_UF = 'RS' LIMIT 1), 'Preparação para o exame prático, com revisão de percurso e baliza.');
SET @instrutor = LAST_INSERT_ID();
INSERT INTO Tb_InstrutorPeriodo (Inp_instrutorid, Inp_periodoid)
SELECT @instrutor, Per_id FROM Tb_Periodo WHERE Per_nome IN ('Tarde', 'Noite');

-- 26. Rafaela Ferreira
INSERT INTO Tb_Usuario (Usu_nome, Usu_email, Usu_senha, Usu_cpf, Usu_genero, Usu_foto, Usu_datacriacao, Usu_statusonline, Usu_ultimaonline) VALUES
('Rafaela Ferreira', 'RafaelaFerreira@email.com', '$2y$10$LSmn6oukS9FuRk6P3QMBQuRlBbe4mGq0FQU/b1e.c6e4UBZ0VpH8y', '04385817685', 'F', '6b0a3d59f51af_RafaelaFerreira.jpg', '2024-07-13 03:14:00', 'online', '2024-07-13 03:14:00');
SET @usuario = LAST_INSERT_ID();
INSERT INTO Tb_Instrutor (Ins_usuarioid, Ins_cnh, Ins_aulapreco, Ins_aulatipo, Ins_cidadeid, Ins_descricao) VALUES
(@usuario, '25280700159', 60, 'AB', (SELECT Cid_id FROM Tb_Cidade WHERE Cid_nome = 'Jundiaí' AND Cid_UF = 'SP' LIMIT 1), 'Aulas práticas com foco em segurança no trânsito e confiança ao volante.');
SET @instrutor = LAST_INSERT_ID();
INSERT INTO Tb_InstrutorPeriodo (Inp_instrutorid, Inp_periodoid)
SELECT @instrutor, Per_id FROM Tb_Periodo WHERE Per_nome IN ('Manhã', 'Noite');

-- 27. Marta García
INSERT INTO Tb_Usuario (Usu_nome, Usu_email, Usu_senha, Usu_cpf, Usu_genero, Usu_foto, Usu_datacriacao, Usu_statusonline, Usu_ultimaonline) VALUES
('Marta García', 'MartaGarcia@email.com', '$2y$10$mCxuE3uKpj5JCswktfYtCOg0QO.ScK9cyk.Okn69oobyI.mOoI09S', '63233735219', 'F', '6b0a3d5a6c3f4_MartaGarcia.jpg', '2026-08-23 04:48:00', 'online', '2026-08-23 04:48:00');
SET @usuario = LAST_INSERT_ID();
INSERT INTO Tb_Instrutor (Ins_usuarioid, Ins_cnh, Ins_aulapreco, Ins_aulatipo, Ins_cidadeid, Ins_descricao) VALUES
(@usuario, '86675347897', 70, 'B', (SELECT Cid_id FROM Tb_Cidade WHERE Cid_nome = 'Pirpirituba' AND Cid_UF = 'PB' LIMIT 1), 'Preparação para o exame prático, com revisão de percurso e baliza.');
SET @instrutor = LAST_INSERT_ID();
INSERT INTO Tb_InstrutorPeriodo (Inp_instrutorid, Inp_periodoid)
SELECT @instrutor, Per_id FROM Tb_Periodo WHERE Per_nome IN ('Tarde');

-- 28. Abbi Pulling
INSERT INTO Tb_Usuario (Usu_nome, Usu_email, Usu_senha, Usu_cpf, Usu_genero, Usu_foto, Usu_datacriacao, Usu_statusonline, Usu_ultimaonline) VALUES
('Abbi Pulling', 'AbbiPulling@email.com', '$2y$10$kZiJ6C4mVeCnXCn8jCZMHO7BZbu25UBOZqBBszKM1LlEsH4TjOlsK', '21236360885', 'F', '6b0a3d5bb01ae_AbbiPulling.png', '2025-07-13 07:18:00', 'online', '2025-07-13 07:18:00');
SET @usuario = LAST_INSERT_ID();
INSERT INTO Tb_Instrutor (Ins_usuarioid, Ins_cnh, Ins_aulapreco, Ins_aulatipo, Ins_cidadeid, Ins_descricao) VALUES
(@usuario, '24456078745', 80, 'B', (SELECT Cid_id FROM Tb_Cidade WHERE Cid_nome = 'Jundiaí' AND Cid_UF = 'SP' LIMIT 1), 'Aulas para quem já tem habilitação e deseja perder o medo de dirigir.');
SET @instrutor = LAST_INSERT_ID();
INSERT INTO Tb_InstrutorPeriodo (Inp_instrutorid, Inp_periodoid)
SELECT @instrutor, Per_id FROM Tb_Periodo WHERE Per_nome IN ('Tarde', 'Noite');

-- 29. Doriane Pin
INSERT INTO Tb_Usuario (Usu_nome, Usu_email, Usu_senha, Usu_cpf, Usu_genero, Usu_foto, Usu_datacriacao, Usu_statusonline, Usu_ultimaonline) VALUES
('Doriane Pin', 'DorianePin@email.com', '$2y$10$ywD06aUZZ1/AyFpdTiVAsefIsz34cJbFeovivgqjvr2LpmfHSZF8W', '90854177590', 'F', '6b0a3d5c9bc95_DorianePin.png', '2025-06-01 20:34:00', 'online', '2025-06-01 20:34:00');
SET @usuario = LAST_INSERT_ID();
INSERT INTO Tb_Instrutor (Ins_usuarioid, Ins_cnh, Ins_aulapreco, Ins_aulatipo, Ins_cidadeid, Ins_descricao) VALUES
(@usuario, '88814401901', 120, 'B', (SELECT Cid_id FROM Tb_Cidade WHERE Cid_nome = 'Barra dos Coqueiros' AND Cid_UF = 'SE' LIMIT 1), 'Aulas para iniciantes, com treino de embreagem, baliza e controle do veículo.');
SET @instrutor = LAST_INSERT_ID();
INSERT INTO Tb_InstrutorPeriodo (Inp_instrutorid, Inp_periodoid)
SELECT @instrutor, Per_id FROM Tb_Periodo WHERE Per_nome IN ('Manhã', 'Tarde', 'Noite');

-- 30. Maya Weug
INSERT INTO Tb_Usuario (Usu_nome, Usu_email, Usu_senha, Usu_cpf, Usu_genero, Usu_foto, Usu_datacriacao, Usu_statusonline, Usu_ultimaonline) VALUES
('Maya Weug', 'MayaWeug@email.com', '$2y$10$mAuCAB7a.pi7EZWUtjxsH.g.3oyTmu147Q1hRadCv/brKxnzCxu/y', '52016128496', 'F', '6b0a3d5de5eec_MayaWeug.jpg', '2025-12-29 20:01:00', 'online', '2025-12-29 20:01:00');
SET @usuario = LAST_INSERT_ID();
INSERT INTO Tb_Instrutor (Ins_usuarioid, Ins_cnh, Ins_aulapreco, Ins_aulatipo, Ins_cidadeid, Ins_descricao) VALUES
(@usuario, '00198152473', 120, 'B', (SELECT Cid_id FROM Tb_Cidade WHERE Cid_nome = 'Jundiaí' AND Cid_UF = 'SP' LIMIT 1), 'Aulas para quem já tem habilitação e deseja perder o medo de dirigir.');
SET @instrutor = LAST_INSERT_ID();
INSERT INTO Tb_InstrutorPeriodo (Inp_instrutorid, Inp_periodoid)
SELECT @instrutor, Per_id FROM Tb_Periodo WHERE Per_nome IN ('Tarde', 'Noite');

-- 31. Chloe Chambers
INSERT INTO Tb_Usuario (Usu_nome, Usu_email, Usu_senha, Usu_cpf, Usu_genero, Usu_foto, Usu_datacriacao, Usu_statusonline, Usu_ultimaonline) VALUES
('Chloe Chambers', 'ChloeChambers@email.com', '$2y$10$fkjQeNx98vS2pVrMxyD/Y.6B4l3VdEdUNvBsVY2g4zT6W3kuJJBVC', '73927319716', 'F', '6b0a3d5e0a919_ChloeChambers.jpg', '2024-09-12 07:13:00', 'online', '2024-09-12 07:13:00');
SET @usuario = LAST_INSERT_ID();
INSERT INTO Tb_Instrutor (Ins_usuarioid, Ins_cnh, Ins_aulapreco, Ins_aulatipo, Ins_cidadeid, Ins_descricao) VALUES
(@usuario, '96780736087', 90, 'AB', (SELECT Cid_id FROM Tb_Cidade WHERE Cid_nome = 'Encanto' AND Cid_UF = 'RN' LIMIT 1), 'Preparação para o exame prático, com revisão de percurso e baliza.');
SET @instrutor = LAST_INSERT_ID();
INSERT INTO Tb_InstrutorPeriodo (Inp_instrutorid, Inp_periodoid)
SELECT @instrutor, Per_id FROM Tb_Periodo WHERE Per_nome IN ('Tarde', 'Noite');

-- 32. Bianca Bustamante
INSERT INTO Tb_Usuario (Usu_nome, Usu_email, Usu_senha, Usu_cpf, Usu_genero, Usu_foto, Usu_datacriacao, Usu_statusonline, Usu_ultimaonline) VALUES
('Bianca Bustamante', 'BiancaBustamante@email.com', '$2y$10$z0DMsFGS/CG/KopWlxl6w.KHv6j17OmgSDRxYF5f3w.5DSrg2OOYC', '59828195305', 'F', '6b0a3d5f06bb7_BiancaBustamante.webp', '2026-03-19 05:18:00', 'online', '2026-03-19 05:18:00');
SET @usuario = LAST_INSERT_ID();
INSERT INTO Tb_Instrutor (Ins_usuarioid, Ins_cnh, Ins_aulapreco, Ins_aulatipo, Ins_cidadeid, Ins_descricao) VALUES
(@usuario, '91827611660', 100, 'B', (SELECT Cid_id FROM Tb_Cidade WHERE Cid_nome = 'Jundiaí' AND Cid_UF = 'SP' LIMIT 1), 'Treino de direção em vias urbanas, rotatórias e estacionamento.');
SET @instrutor = LAST_INSERT_ID();
INSERT INTO Tb_InstrutorPeriodo (Inp_instrutorid, Inp_periodoid)
SELECT @instrutor, Per_id FROM Tb_Periodo WHERE Per_nome IN ('Tarde', 'Noite');

-- 33. Lia Block
INSERT INTO Tb_Usuario (Usu_nome, Usu_email, Usu_senha, Usu_cpf, Usu_genero, Usu_foto, Usu_datacriacao, Usu_statusonline, Usu_ultimaonline) VALUES
('Lia Block', 'LiaBlock@email.com', '$2y$10$wwBGlM0xzh8zORJsK4COFegwCBywP0vftxwW.tf0jwDrIPrl0VEjS', '42038178038', 'F', '6b0a3d6015a53_LiaBlock.jpg', '2026-02-12 05:01:00', 'online', '2026-02-12 05:01:00');
SET @usuario = LAST_INSERT_ID();
INSERT INTO Tb_Instrutor (Ins_usuarioid, Ins_cnh, Ins_aulapreco, Ins_aulatipo, Ins_cidadeid, Ins_descricao) VALUES
(@usuario, '57803704121', 100, 'B', (SELECT Cid_id FROM Tb_Cidade WHERE Cid_nome = 'Jundiaí' AND Cid_UF = 'SP' LIMIT 1), 'Treino de direção em vias urbanas, rotatórias e estacionamento.');
SET @instrutor = LAST_INSERT_ID();
INSERT INTO Tb_InstrutorPeriodo (Inp_instrutorid, Inp_periodoid)
SELECT @instrutor, Per_id FROM Tb_Periodo WHERE Per_nome IN ('Tarde');

-- 34. Hamda Al Qubaisi
INSERT INTO Tb_Usuario (Usu_nome, Usu_email, Usu_senha, Usu_cpf, Usu_genero, Usu_foto, Usu_datacriacao, Usu_statusonline, Usu_ultimaonline) VALUES
('Hamda Al Qubaisi', 'HamdaAlQubaisi@email.com', '$2y$10$pCpAFyehVs4LrgB95e2.WuUmG0ZNUe9RAQrLcKbNjpoB1/sor.iyi', '82889837076', 'F', '6b0a3d6112417_HamdaAlQubaisi.png', '2025-10-24 17:02:00', 'online', '2025-10-24 17:02:00');
SET @usuario = LAST_INSERT_ID();
INSERT INTO Tb_Instrutor (Ins_usuarioid, Ins_cnh, Ins_aulapreco, Ins_aulatipo, Ins_cidadeid, Ins_descricao) VALUES
(@usuario, '85386713006', 130, 'B', (SELECT Cid_id FROM Tb_Cidade WHERE Cid_nome = 'Quixelô' AND Cid_UF = 'CE' LIMIT 1), 'Aulas para iniciantes, com treino de embreagem, baliza e controle do veículo.');
SET @instrutor = LAST_INSERT_ID();
INSERT INTO Tb_InstrutorPeriodo (Inp_instrutorid, Inp_periodoid)
SELECT @instrutor, Per_id FROM Tb_Periodo WHERE Per_nome IN ('Manhã', 'Noite');

COMMIT;

-- Senha de todos: Senha@123
USE MatchMarcha;
SET NAMES utf8mb4;

INSERT INTO Tb_Usuario
    (Usu_nome, Usu_email, Usu_senha, Usu_cpf, Usu_genero, Usu_foto, Usu_statusonline)
VALUES
    ('Tomás Wong', 'wongtomas564@gmail.com', '$2y$12$y1qrTiddpGqLi5D/gzeWwO9Ktz0wxnpm2uq94cNkgWd9rFw.N.q.e', '47626328809', 'M', '6b0a3f30059e7_member2.jpg', 'online'),
    ('Luan Pascoal do Bem Silva', 'luanpascoal14@gmail.com', '$2y$12$36ryH.oQ2IXTtprC6Lt4rutvn1Uu/b4/bwYY.zeNLt0Bx8oTkciKm', '21054812055', 'M', '6b0a3fefa53ed_1794715804177.jpg', 'online'),
    ('Vinicius Rosa Tega', 'viniciustega10@gmail.com', '$2y$12$hDMqWd0/VijQJtyATsLXpunypGvFcxRlXNHgkflCcd7JoB9pWXk4y', '32016991011', 'M', '6b0a40b08b214_1787955466807.png', 'online'),
    ('Heitor Henrique Lima', 'henriqueheitor856@gmail.com', '$2y$12$RGxgJySYKKTeCC57ljJRD.b6ZaUsm/VUA14zOHf6brsLHWFf1iYJC', '89153018036', 'M', '6b0a40f89eb57_1705085763766.jpg', 'online'),
    ('Eric Rodrigues de Oliveira', 'ericr.apk@gmail.com', '$2y$12$w4ARNqAaHvwqcAMtCH//UOe3Ghh/84HE/FA9ubt4VOCyooCG3SBju', '44149744025', 'M', '6b0a413c8db1e_1757431774463.png', 'online');