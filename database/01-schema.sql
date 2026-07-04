-- =====================================================================
-- Cadastro de Pessoas - Schema base (PostgreSQL)
-- Estrutura conforme a especificação; os comentários documentam decisões
-- de implementação. Ajustes opcionais em 02-indices-opcionais.sql.
-- =====================================================================

-- Recomendado criar o banco com encoding UTF-8 (os retornos do ViaCEP têm
-- acentuação). Ex.:
--   CREATE DATABASE desafio_tecnico WITH ENCODING 'UTF8' TEMPLATE template0;

-- ---------------------------------------------------------------------
-- pessoa
-- ---------------------------------------------------------------------
CREATE TABLE pessoa (
    idpessoa    bigserial     NOT NULL,  -- cria a sequence pessoa_idpessoa_seq (usada pelo insert em lote)
    flnatureza  int2          NOT NULL,  -- 1 = Física / 2 = Jurídica
    dsdocumento varchar(20)   NOT NULL,  -- CPF/CNPJ; a aplicação armazena somente dígitos
    nmprimeiro  varchar(100)  NOT NULL,  -- PF: nome / PJ: razão social
    nmsegundo   varchar(100)  NOT NULL,  -- PF: sobrenome / PJ: nome fantasia
    dtregistro  date          NULL,      -- default CURRENT_DATE aplicado pela aplicação
    CONSTRAINT pessoa_pk PRIMARY KEY (idpessoa)
);

-- ---------------------------------------------------------------------
-- endereco (1 pessoa -> N endereços)
-- A FK garante que endereço tem pessoa; a regra inversa ("pessoa sempre com
-- endereço") é de negócio e é garantida pela aplicação em transação única.
-- ---------------------------------------------------------------------
CREATE TABLE endereco (
    idendereco bigserial    NOT NULL,   -- cria a sequence endereco_idendereco_seq
    idpessoa   int8         NOT NULL,
    dscep      varchar(15)  NULL,       -- opcional; a aplicação armazena 8 dígitos
    CONSTRAINT endereco_pk PRIMARY KEY (idendereco),
    CONSTRAINT endereco_fk_pessoa FOREIGN KEY (idpessoa)
        REFERENCES pessoa(idpessoa) ON DELETE CASCADE
);

CREATE INDEX endereco_idpessoa ON endereco (idpessoa);

-- ---------------------------------------------------------------------
-- endereco_integracao (1:1 com endereco; PK = idendereco)
-- Preenchida pela rotina de integração com o ViaCEP. Como a PK é fixa, a
-- gravação usa INSERT ... ON CONFLICT DO UPDATE (reexecução não duplica).
-- Mapeamento com o JSON do ViaCEP:
--   dsuf <- uf | nmcidade <- localidade | nmbairro <- bairro
--   nmlogradouro <- logradouro | dscomplemento <- complemento
-- ---------------------------------------------------------------------
CREATE TABLE endereco_integracao (
    idendereco    bigint        NOT NULL,
    dsuf          varchar(50)   NULL,
    nmcidade      varchar(100)  NULL,
    nmbairro      varchar(50)   NULL,
    nmlogradouro  varchar(100)  NULL,
    dscomplemento varchar(100)  NULL,
    CONSTRAINT enderecointegracao_pk PRIMARY KEY (idendereco),
    CONSTRAINT enderecointegracao_fk_endereco FOREIGN KEY (idendereco)
        REFERENCES endereco(idendereco) ON DELETE CASCADE
);
