WITH base AS (
    SELECT codigo_fornecedor AS f, codigo_item_catalogo, unidade_medida,
           EXTRACT(YEAR FROM "data")::int AS ano, nome_municipio,
           AVG(valor_unitario_resultado) AS p
    FROM contratacoes
    WHERE valor_unitario_resultado >= 0.10
      AND codigo_item_catalogo IS NOT NULL
      AND material_ou_servico = 'M'
    GROUP BY 1, 2, 3, 4, 5
),
mesmo_fornecedor AS (
    SELECT 'Mesmo fornecedor' AS grupo, (MAX(p) / MIN(p) - 1) * 100 AS dif
    FROM base
    WHERE f IS NOT NULL
    GROUP BY f, codigo_item_catalogo, unidade_medida, ano
    HAVING COUNT(*) >= 2
),
mercado_base AS (
    SELECT codigo_item_catalogo, unidade_medida, ano, nome_municipio, AVG(p) AS p
    FROM base
    GROUP BY 1, 2, 3, 4
),
mercado AS (
    SELECT 'Mercado (qualquer fornecedor)' AS grupo, (MAX(p) / MIN(p) - 1) * 100 AS dif
    FROM mercado_base
    GROUP BY codigo_item_catalogo, unidade_medida, ano
    HAVING COUNT(*) >= 2
),
todos AS (
    SELECT * FROM mesmo_fornecedor
    UNION ALL
    SELECT * FROM mercado
)
SELECT
    CASE
        WHEN dif < 1    THEN '1. Igual (<1%)'
        WHEN dif <= 20  THEN '2. Parecido (1-20%)'
        WHEN dif <= 100 THEN '3. Diferente (20-100%)'
        ELSE                 '4. Exagerado (>100%)'
    END AS faixa_diferenca,
    grupo,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (PARTITION BY grupo), 1) AS pct_casos
FROM todos
GROUP BY 1, 2
ORDER BY 1, 2;
