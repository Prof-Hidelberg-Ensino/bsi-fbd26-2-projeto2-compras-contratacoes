WITH por_fornecedor AS (
    SELECT
        nome_municipio,
        nome_fornecedor,
        SUM(valor_total_resultado) AS valor,
        ROW_NUMBER() OVER (
            PARTITION BY nome_municipio
            ORDER BY SUM(valor_total_resultado) DESC
        ) AS posicao
    FROM contratacoes
    WHERE nome_fornecedor IS NOT NULL
      AND valor_total_resultado > 0
      [[AND nome_municipio ILIKE CONCAT('%', {{municipio}}, '%')]]
    GROUP BY nome_municipio, nome_fornecedor
)
SELECT
    nome_municipio AS municipio,
    ROUND(100 * SUM(valor) FILTER (WHERE posicao <= 5) / SUM(valor), 1) AS pct_top5_fornecedores
FROM por_fornecedor
GROUP BY nome_municipio
ORDER BY pct_top5_fornecedores DESC;
