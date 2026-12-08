WITH media_item AS (
    SELECT codigo_item_catalogo, unidade_medida,
           AVG(valor_unitario_resultado) AS media
    FROM contratacoes
    WHERE valor_unitario_resultado > 0
    GROUP BY codigo_item_catalogo, unidade_medida
)
SELECT
    c.nome_municipio                                                AS municipio,
    ROUND(AVG(c.valor_unitario_resultado / m.media) * 100 - 100, 1) AS pct_vs_media
FROM contratacoes c
JOIN media_item m
  ON  m.codigo_item_catalogo = c.codigo_item_catalogo
  AND m.unidade_medida IS NOT DISTINCT FROM c.unidade_medida
WHERE c.valor_unitario_resultado > 0
  [[AND c.nome_municipio ILIKE CONCAT('%', {{municipio}}, '%')]]
GROUP BY c.nome_municipio
HAVING COUNT(*) >= 10
ORDER BY pct_vs_media DESC;
