SELECT
    nome_municipio AS municipio,
    COUNT(*)       AS itens,
    ROUND(
        PERCENTILE_CONT(0.5) WITHIN GROUP (
            ORDER BY (valor_unitario_resultado / valor_unitario_estimado - 1) * 100
        )::numeric
    , 1)           AS mediana_pct_vs_estimado
FROM contratacoes
WHERE valor_unitario_resultado > 0
  AND valor_unitario_estimado > 0
  [[AND nome_municipio ILIKE CONCAT('%', {{municipio}}, '%')]]
GROUP BY nome_municipio
ORDER BY itens DESC;
