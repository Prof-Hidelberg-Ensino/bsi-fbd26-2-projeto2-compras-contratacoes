/*DROP TABLE IF EXISTS contratacoes_*Municipio*;

CREATE TABLE contratacoes_*Municipio*(
    id                        SERIAL PRIMARY KEY,

    -- MUNICÍPIO
    id_municipio              INTEGER,
    nome_municipio            VARCHAR(100),
    uf                        CHAR(2),
    codigo_ibge               CHAR(7),

    -- ÓRGÃO_PÚBLICO
    cnpj_orgao                CHAR(14),
    codigo_unidade            VARCHAR(10),
    nome_orgao                VARCHAR(255),
    esfera                    CHAR(1),
    poder                     CHAR(1),

    -- CONTRATAÇÃO
    id_compra                 VARCHAR(20),
    id_contratacao_pncp       VARCHAR(50),
    numero_controle_pncp      VARCHAR(50),
    data                      DATE,
    modalidade                VARCHAR(50),
    valor_estimado            NUMERIC(15,2),
    valor_homologado          NUMERIC(15,2),

    -- CATÁLOGO_ITEM
    codigo_item_catalogo      INTEGER,
    material_ou_servico       CHAR(1),
    material_ou_servico_nome  VARCHAR(255),
    codigo_pdm                VARCHAR(20),
    codigo_ncm                VARCHAR(10),

    -- ITEM_CONTRATAÇÃO
    id_compra_item            VARCHAR(30),
    descricao_resumida        VARCHAR(255),
    quantidade                NUMERIC(15,4),
    unidade_medida            VARCHAR(30),
    valor_unitario_estimado   NUMERIC(15,2),
    valor_total               NUMERIC(15,2),

    -- FORNECEDOR
    codigo_fornecedor         VARCHAR(14),
    nome_fornecedor           VARCHAR(255),

    -- FORNECE (resultado)
    quantidade_resultado      NUMERIC(15,4),
    valor_unitario_resultado  NUMERIC(15,2),
    valor_total_resultado     NUMERIC(15,2),
    situacao                  VARCHAR(50),
    data_resultado            DATE
);*/

  -- Busca todos os dados de recife
SELECT * FROM contratacoes_recife;

  -- Busca todos os dados de Petrolina
--SELECT * FROM contratacoes_petrolina;

  -- Busca todos os dados de Caruaru
--SELECT * FROM contratacoes_caruaru;

  -- Busca todos os dados de Belo Jardim
--SELECT * FROM contratacoes_belo_jardim;

  -- Lista os Municipios usados na pesquisa
/*SELECT DISTINCT nome_municipio
FROM contratacoes
ORDER BY nome_municipio;*/

  -- Itens Homologados
/*SELECT nome_municipio, COUNT(*) AS itens_homologados
FROM contratacoes
WHERE situacao ILIKE 'homologado'
GROUP BY nome_municipio
ORDER BY itens_homologados DESC;*/

  --Pesquisa de Comparação de preços divididos entre exageradosn diferentes e normais
/*WITH base AS (
    SELECT codigo_fornecedor,
           MIN(nome_fornecedor)            AS fornecedor,
           codigo_item_catalogo,
           MIN(descricao_resumida)         AS item,
           unidade_medida,
           EXTRACT(YEAR FROM "data")::int  AS ano,
           nome_municipio,
           AVG(valor_unitario_resultado)   AS p,
           SUM(quantidade_resultado)       AS qtd
    FROM contratacoes
    WHERE valor_unitario_resultado >= 0.10
      AND material_ou_servico = 'M'
      AND LENGTH(codigo_fornecedor) = 14
      AND situacao ILIKE 'homologado'
    GROUP BY codigo_fornecedor, codigo_item_catalogo, unidade_medida, ano, nome_municipio
),
itens AS (
    SELECT
        codigo_fornecedor,
        MIN(fornecedor)                                                AS fornecedor,
        codigo_item_catalogo::text                                     AS codigo_item,
        MIN(item)                                                      AS item,
        unidade_medida,
        ano,
        COUNT(*)                                                       AS qtd_municipios,
        ROUND(AVG(p) FILTER (WHERE nome_municipio = 'RECIFE'), 2)      AS preco_recife,
        ROUND(AVG(p) FILTER (WHERE nome_municipio = 'PETROLINA'), 2)   AS preco_petrolina,
        ROUND(AVG(p) FILTER (WHERE nome_municipio = 'CARUARU'), 2)     AS preco_caruaru,
        ROUND(AVG(p) FILTER (WHERE nome_municipio = 'BELO JARDIM'), 2) AS preco_belo_jardim,
        ROUND(MIN(p), 2)                                               AS menor_preco,
        (ARRAY_AGG(nome_municipio ORDER BY p ASC))[1]                  AS municipio_mais_barato,
        ROUND(MAX(p), 2)                                               AS maior_preco,
        (ARRAY_AGG(nome_municipio ORDER BY p DESC))[1]                 AS municipio_mais_caro,
        ROUND(SUM(qtd), 2)                                             AS qtd_total_vendida,
        ROUND((MAX(p) / MIN(p) - 1) * 100, 1)                          AS diferenca_pct
    FROM base
    GROUP BY codigo_fornecedor, codigo_item_catalogo, unidade_medida, ano
    HAVING COUNT(*) >= 2
),
perfil_empresa AS (
    SELECT codigo_fornecedor,
           COUNT(*)                                                                      AS itens_da_empresa,
           ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY diferenca_pct)::numeric, 1) AS dif_mediana_empresa
    FROM itens
    GROUP BY codigo_fornecedor
)
SELECT
    i.fornecedor,
    i.codigo_fornecedor                                   AS cnpj,
    i.codigo_item,
    i.item,
    i.unidade_medida,
    i.ano,
    i.qtd_municipios,
    i.preco_recife,
    i.preco_petrolina,
    i.preco_caruaru,
    i.preco_belo_jardim,
    i.menor_preco,
    i.municipio_mais_barato,
    i.maior_preco,
    i.municipio_mais_caro,
    i.qtd_total_vendida,
    i.diferenca_pct,
    CASE WHEN i.diferenca_pct < 1    THEN 'Igual'
         WHEN i.diferenca_pct <= 20  THEN 'Parecido'
         WHEN i.diferenca_pct <= 100 THEN 'Diferente'
         ELSE 'Exagerado' END                             AS classificacao_item,
    pe.itens_da_empresa,
    pe.dif_mediana_empresa,
    CASE WHEN pe.dif_mediana_empresa <= 20  THEN 'Preços normais'
         WHEN pe.dif_mediana_empresa <= 100 THEN 'Preços diferentes'
         ELSE 'Preços exagerados' END                     AS perfil_empresa
FROM itens i
JOIN perfil_empresa pe ON pe.codigo_fornecedor = i.codigo_fornecedor
ORDER BY pe.dif_mediana_empresa DESC, i.fornecedor, i.diferenca_pct DESC;*/

  --Tabela que mostra os registros válidos, total e por cidade
/*SELECT
    nome_municipio,
    COUNT(*)                                              AS total_registros,
    COUNT(*) FILTER (WHERE valor_unitario_resultado > 0
                       AND codigo_fornecedor IS NOT NULL) AS registros_validos,
    COUNT(*) FILTER (WHERE valor_unitario_resultado IS NULL
                        OR valor_unitario_resultado <= 0) AS sem_preco,
    ROUND(100.0 * COUNT(*) FILTER (WHERE valor_unitario_resultado > 0
                                     AND codigo_fornecedor IS NOT NULL)
          / COUNT(*), 1)                                  AS pct_validos
FROM contratacoes
GROUP BY nome_municipio

UNION ALL

SELECT
    'TOTAL',
    COUNT(*),
    COUNT(*) FILTER (WHERE valor_unitario_resultado > 0 AND codigo_fornecedor IS NOT NULL),
    COUNT(*) FILTER (WHERE valor_unitario_resultado IS NULL OR valor_unitario_resultado <= 0),
    ROUND(100.0 * COUNT(*) FILTER (WHERE valor_unitario_resultado > 0 AND codigo_fornecedor IS NOT NULL) / COUNT(*), 1)
FROM contratacoes
ORDER BY total_registros DESC;*/

