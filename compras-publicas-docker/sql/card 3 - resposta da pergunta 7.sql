SELECT
    codigo_item_catalogo::text                  AS codigo_item_catalogo,
    MIN(descricao_resumida)                     AS item,
    unidade_medida,
    nome_fornecedor                             AS fornecedor,
    COUNT(*)                                    AS qtd_vendas,
    COUNT(DISTINCT valor_unitario_resultado)    AS qtd_precos_diferentes,
    MIN(valor_unitario_resultado)               AS menor_preco,
    MAX(valor_unitario_resultado)               AS maior_preco,
    ROUND(
        (MAX(valor_unitario_resultado) - MIN(valor_unitario_resultado))
        / MIN(valor_unitario_resultado) * 100
    , 1)                                        AS diferenca_pct
FROM contratacoes
WHERE valor_unitario_resultado > 0
  AND nome_fornecedor IS NOT NULL
  [[AND nome_municipio ILIKE CONCAT('%', {{municipio}}, '%')]]
GROUP BY codigo_item_catalogo, unidade_medida, codigo_fornecedor, nome_fornecedor
HAVING COUNT(DISTINCT valor_unitario_resultado) > 1
ORDER BY diferenca_pct DESC
LIMIT 50;
