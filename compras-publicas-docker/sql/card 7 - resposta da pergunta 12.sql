WITH estatisticas AS (
    SELECT
        codigo_item_catalogo,
        unidade_medida,
        AVG(valor_unitario_resultado)         AS media,
        STDDEV_SAMP(valor_unitario_resultado) AS desvio
    FROM contratacoes
    WHERE valor_unitario_resultado > 0
    GROUP BY codigo_item_catalogo, unidade_medida
    HAVING COUNT(*) >= 5
)
SELECT
    c.descricao_resumida                                        AS item,
    c.unidade_medida,
    c.nome_fornecedor                                           AS fornecedor,
    c.nome_municipio                                            AS municipio,
    c.valor_unitario_resultado                                  AS preco,
    ROUND(e.media, 2)                                           AS media_do_item,
    ROUND((c.valor_unitario_resultado - e.media) / e.desvio, 2) AS z_score,
    CASE WHEN c.valor_unitario_resultado > e.media
         THEN 'Muito ACIMA da média'
         ELSE 'Muito ABAIXO da média'
    END                                                         AS situacao_preco
FROM contratacoes c
JOIN estatisticas e
  ON  e.codigo_item_catalogo = c.codigo_item_catalogo
  AND e.unidade_medida IS NOT DISTINCT FROM c.unidade_medida
WHERE c.valor_unitario_resultado > 0
  AND e.desvio > 0
  AND ABS((c.valor_unitario_resultado - e.media) / e.desvio) > 2
  [[AND c.nome_municipio ILIKE CONCAT('%', {{municipio}}, '%')]]
ORDER BY ABS((c.valor_unitario_resultado - e.media) / e.desvio) DESC
LIMIT 50;
