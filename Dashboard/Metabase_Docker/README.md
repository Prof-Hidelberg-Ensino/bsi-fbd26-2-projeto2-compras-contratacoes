# Compras públicas – os preços são parecidos ou mudam de forma exagerada?

Projeto da disciplina de Fundamentos de Banco de Dados (BSI). Dashboard no **Metabase**
sobre compras públicas (dados do PNCP) de quatro municípios de Pernambuco:
**Recife, Petrolina, Caruaru e Belo Jardim** (2023–2025).

**Pergunta principal:** um mesmo fornecedor, vendendo o mesmo item para municípios diferentes
no mesmo período, pratica preços iguais ou muito diferentes?

## Resultado principal (materiais, preço unitário homologado)

| Diferença entre menor e maior preço | Mesmo fornecedor | Mercado (qualquer fornecedor) |
|---|---|---|
| Igual (< 1%) | 15,6% | 3,2% |
| Parecido (1–20%) | 54,5% | 34,0% |
| Diferente (20–100%) | 22,6% | 36,7% |
| Exagerado (> 100%) | 7,3% | 26,1% |
| **Diferença mediana** | **9,2%** | **31,7%** |

O mesmo fornecedor costuma cobrar preços parecidos entre municípios; a variação grande vem de
fornecedores diferentes e, principalmente, de serviços, cuja unidade de medida ("UNIDADE")
não é padronizada.

## Como rodar

Pré-requisito: [Docker Desktop](https://www.docker.com/products/docker-desktop/) aberto.

```bash
git clone <url-deste-repositorio>
cd <pasta-do-repositorio>
docker compose up -d
```

Na primeira vez o Postgres carrega o backup (`postgres-init/01_projeto_fbd.sql.gz`) e o Metabase inicia: espere cerca de **2 minutos**.

Depois abra **http://localhost:3000** e entre com o usuário de demonstração:

| E-mail | Senha |
|---|---|
| `professor@demo.com` | `Compras2026!` |

O painel **compras públicas** abre direto, já conectado ao banco, com os 13 cards e o filtro **Município**
(digite `RECIFE`, `PETROLINA`, `CARUARU` ou `BELO JARDIM`; vazio = todos).

Para desligar: `docker compose down` (os dados continuam salvos para a próxima vez).

> Se a porta 3000 já estiver em uso no seu PC, troque `"3000:3000"` por `"3001:3000"` no `docker-compose.yml` e acesse `http://localhost:3001`.

Para acessar o banco pelo pgAdmin/DBeaver: `localhost`, porta **5433**, banco `Projeto FBD`, usuário `postgres`, senha `postgres`.

## Estrutura

```
docker-compose.yml        Postgres 18 + Metabase 0.65
postgres-init/            backup do banco (4 tabelas + view `contratacoes`)
metabase-data/            banco interno do Metabase com o painel já montado
sql/                      consultas de cada card do dashboard
docs/                     tutorial para remontar o painel do zero, se quiser
```

## Banco de dados

Uma tabela por município (`contratacoes_recife`, `contratacoes_petrolina`, `contratacoes_caruaru`,
`contratacoes_belo_jardim`) com a mesma estrutura, unidas pela view **`contratacoes`**, que é a
usada por todas as consultas.

| Município | Itens | Com preço homologado |
|---|---|---|
| Recife | 59.461 | 41.444 |
| Petrolina | 12.736 | 10.286 |
| Belo Jardim | 5.605 | 4.567 |
| Caruaru | 3.522 | 2.919 |

## Perguntas respondidas no dashboard

1–5. Preço médio, fornecedor do menor e do maior preço, diferença % e itens com maior diferença  
6. Fornecedores que atendem o mesmo item em municípios diferentes  
7. Mesmo fornecedor com preços diferentes para o mesmo item  
8–9. Municípios que pagam mais e menos (comparado à média de cada item)  
10. Variação dos preços entre 2023 e 2025  
11. Fornecedores com mais contratos  
12. Preços muito acima ou abaixo da média (z-score > 2)  
Extra: concentração nos 5 maiores fornecedores, contratado vs. estimado, média e mediana dos valores das contratações
(estimado × homologado) e tabela completa fornecedor × município.

## Limitações

- Comparamos o **preço unitário** (`valor_unitario_resultado`), agrupando por código do item e unidade de medida.
- Em serviços, "UNIDADE" costuma representar o contrato inteiro, o que gera diferenças artificiais; a análise principal usa só materiais.
- Itens fracassados, desertos ou cancelados não têm fornecedor nem preço e ficam fora das contas de preço.
- Em Petrolina, 1.161 itens (155 compras) não têm modalidade nem valor estimado nas fontes.
- O valor estimado tem erros de cadastro: contratos da Operação Carro-Pipa (Petrolina) informam o valor do programa inteiro
  (R$ 261 mi) e algumas compras de Recife têm estimativas na casa dos trilhões. Os gráficos de média e mediana descartam
  compras cujo estimado é mais de 10× maior ou menor que o homologado.
