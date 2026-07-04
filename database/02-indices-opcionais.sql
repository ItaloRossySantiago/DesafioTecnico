-- =====================================================================
-- Ajustes OPCIONAIS. Nenhum altera colunas ou constraints do schema base.
-- =====================================================================

-- 1) Acelera a busca de endereços pendentes de integração.
--    Índice parcial: só indexa linhas com CEP preenchido.
CREATE INDEX IF NOT EXISTS endereco_dscep_idx
    ON endereco (dscep)
    WHERE dscep IS NOT NULL AND dscep <> '';

-- 2) Unicidade de documento (CPF/CNPJ). A aplicação valida duplicidade
--    (409 no insert/update; ignorados e reportados no lote); o índice único
--    cobre a corrida entre a checagem e o INSERT de requisições simultâneas.
--    A expressão compara apenas os dígitos, cobrindo valores gravados com
--    máscara. Obs.: a criação falha se a tabela já contiver duplicados.
CREATE UNIQUE INDEX IF NOT EXISTS pessoa_documento_unico
    ON pessoa (regexp_replace(dsdocumento, '[^0-9]', '', 'g'));

-- 3) Consulta usada pela rotina de integração (referência):
--
--    SELECT e.idendereco, e.dscep
--    FROM endereco e
--    LEFT JOIN endereco_integracao ei ON ei.idendereco = e.idendereco
--    WHERE e.dscep IS NOT NULL AND e.dscep <> ''
--      AND ei.idendereco IS NULL;
