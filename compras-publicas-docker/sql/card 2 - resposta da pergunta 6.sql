SELECT
    codigo_item_catalogo::text                                    AS codigo_item_catalogo,
    MIN(descricao_resumida)                                       AS item,
    MIN(unidade_medida)                                           AS unidade_medida,
    MIN(nome_fornecedor)                                          AS fornecedor,
    COUNT(DISTINCT UPPER(TRIM(nome_municipio)))                   AS qtd_municipios,
    STRING_AGG(DISTINCT UPPER(TRIM(nome_municipio)), ', ')        AS municipios
FROM contratacoes
WHERE COALESCE(codigo_fornecedor, nome_fornecedor) IS NOT NULL
  AND nome_municipio IS NOT NULL
GROUP BY codigo_item_catalogo, COALESCE(codigo_fornecedor, nome_fornecedor)
HAVING COUNT(DISTINCT UPPER(TRIM(nome_municipio))) > 1
   [[AND BOOL_OR(nome_municipio ILIKE CONCAT('%', {{municipio}}, '%'))]]
ORDER BY qtd_municipios DESC, item
LIMIT 100;
