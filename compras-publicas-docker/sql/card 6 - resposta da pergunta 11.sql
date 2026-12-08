SELECT
    nome_fornecedor           AS fornecedor,
    COUNT(DISTINCT id_compra) AS qtd_contratos
FROM contratacoes
WHERE nome_fornecedor IS NOT NULL
  [[AND nome_municipio ILIKE CONCAT('%', {{municipio}}, '%')]]
GROUP BY codigo_fornecedor, nome_fornecedor
ORDER BY qtd_contratos DESC
LIMIT 10;
