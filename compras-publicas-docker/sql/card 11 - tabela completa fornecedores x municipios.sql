WITH base AS (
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
    i.fornecedor, i.codigo_fornecedor AS cnpj, i.codigo_item, i.item, i.unidade_medida, i.ano,
    i.qtd_municipios, i.preco_recife, i.preco_petrolina, i.preco_caruaru, i.preco_belo_jardim,
    i.menor_preco, i.municipio_mais_barato, i.maior_preco, i.municipio_mais_caro,
    i.qtd_total_vendida, i.diferenca_pct,
    CASE WHEN i.diferenca_pct < 1 THEN 'Igual' WHEN i.diferenca_pct <= 20 THEN 'Parecido'
         WHEN i.diferenca_pct <= 100 THEN 'Diferente' ELSE 'Exagerado' END AS classificacao_item,
    pe.itens_da_empresa, pe.dif_mediana_empresa,
    CASE WHEN pe.dif_mediana_empresa <= 20 THEN 'Preços normais'
         WHEN pe.dif_mediana_empresa <= 100 THEN 'Preços diferentes'
         ELSE 'Preços exagerados' END AS perfil_empresa
FROM itens i
JOIN perfil_empresa pe ON pe.codigo_fornecedor = i.codigo_fornecedor
ORDER BY pe.dif_mediana_empresa DESC, i.fornecedor, i.diferenca_pct DESC;
