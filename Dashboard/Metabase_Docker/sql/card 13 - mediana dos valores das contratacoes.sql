WITH compras AS (
    SELECT DISTINCT ON (id_compra)
           id_compra, nome_municipio, valor_estimado, valor_homologado
    FROM contratacoes
    WHERE valor_homologado > 0
      AND valor_estimado BETWEEN valor_homologado * 0.1 AND valor_homologado * 10
      [[AND nome_municipio ILIKE CONCAT('%', {{municipio}}, '%')]]
    ORDER BY id_compra
)
SELECT
    nome_municipio AS municipio,
    ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY valor_estimado)::numeric, 2)   AS mediana_valor_estimado,
    ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY valor_homologado)::numeric, 2) AS mediana_valor_homologado
FROM compras
GROUP BY nome_municipio
ORDER BY mediana_valor_homologado DESC;
