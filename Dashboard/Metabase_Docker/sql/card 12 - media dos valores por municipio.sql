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
    nome_municipio                    AS municipio,
    ROUND(AVG(valor_estimado), 2)     AS media_valor_estimado,
    ROUND(AVG(valor_homologado), 2)   AS media_valor_homologado
FROM compras
GROUP BY nome_municipio
ORDER BY media_valor_homologado DESC;
