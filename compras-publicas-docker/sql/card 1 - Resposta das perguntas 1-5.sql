SELECT
    codigo_item_catalogo::text                                      AS codigo_item_catalogo,
    MIN(descricao_resumida)                                         AS item,
    unidade_medida,
    COUNT(*)                                                        AS qtd_registros,
    ROUND(AVG(valor_unitario_resultado), 2)                         AS preco_medio,
    MIN(valor_unitario_resultado)                                   AS menor_preco,
    (ARRAY_AGG(nome_fornecedor ORDER BY valor_unitario_resultado ASC))[1]  AS fornecedor_menor_preco,
    MAX(valor_unitario_resultado)                                   AS maior_preco,
    (ARRAY_AGG(nome_fornecedor ORDER BY valor_unitario_resultado DESC))[1] AS fornecedor_maior_preco,
    ROUND(
        (MAX(valor_unitario_resultado) - MIN(valor_unitario_resultado))
        / MIN(valor_unitario_resultado) * 100
    , 1)                                                            AS diferenca_pct
FROM contratacoes
WHERE valor_unitario_resultado > 0
  AND nome_fornecedor IS NOT NULL
  [[AND nome_municipio ILIKE CONCAT('%', {{municipio}}, '%')]]
GROUP BY codigo_item_catalogo, unidade_medida
HAVING COUNT(*) >= 2
ORDER BY diferenca_pct DESC
LIMIT 50;
