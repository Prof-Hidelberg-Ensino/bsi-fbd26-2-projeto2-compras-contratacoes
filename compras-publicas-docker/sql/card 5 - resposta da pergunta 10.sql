WITH media_item AS (
    SELECT codigo_item_catalogo, unidade_medida,
           AVG(valor_unitario_resultado) AS media
    FROM contratacoes
    WHERE valor_unitario_resultado > 0
      AND "data" BETWEEN '2023-01-01' AND '2025-12-31'
    GROUP BY codigo_item_catalogo, unidade_medida
)
SELECT
    EXTRACT(YEAR FROM c."data")::int::text                          AS ano,
    ROUND(AVG(c.valor_unitario_resultado / m.media) * 100 - 100, 1) AS pct_vs_media_do_item
FROM contratacoes c
JOIN media_item m
  ON  m.codigo_item_catalogo = c.codigo_item_catalogo
  AND m.unidade_medida IS NOT DISTINCT FROM c.unidade_medida
WHERE c.valor_unitario_resultado > 0
  AND c."data" BETWEEN '2023-01-01' AND '2025-12-31'
  [[AND c.nome_municipio ILIKE CONCAT('%', {{municipio}}, '%')]]
GROUP BY 1
ORDER BY 1;
