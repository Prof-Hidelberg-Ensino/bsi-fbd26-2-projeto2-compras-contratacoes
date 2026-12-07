# Projeto de Banco de Dados — Compras Públicas

Projeto da disciplina de **Fundamentos de Banco de Dados — 2026.2**.

## Equipe

* Jeferson
* Samuel
* Renally
* Henrique
* Kauan

## Tema

**Concentração de fornecedores, comparação de preços e diferença entre valor estimado e contratado nas contratações públicas de quatro municípios de Pernambuco.**

## Objetivo

Desenvolver um banco de dados relacional a partir de dados reais de compras públicas, utilizando a API de Dados Abertos do Compras.gov.br.

Os dados serão analisados, modelados e implementados utilizando **PostgreSQL**.

## Escopo e esclarecimento

O recorte do projeto é **geográfico**: considera as contratações publicadas no PNCP por órgãos sediados em **Belo Jardim, Caruaru, Petrolina e Recife** (Pernambuco), entre **2023 e 2025**.

Por isso, a base não contém apenas prefeituras e órgãos municipais. Ela inclui também órgãos de outras esferas (federal e estadual) localizados nesses municípios, que compram para outras regiões do país. Em Belo Jardim, por exemplo, 101 das 1.371 contratações do recorte são do Instituto Federal de Pernambuco (campus Belo Jardim). Em Recife a presença de órgãos federais é maior (DNIT, UFPE, UFRPE, Justiça Federal e Banco Central, entre outros), o que eleva os valores médios e exige cuidado ao comparar os municípios.

A coluna `esfera` da tabela `contratacoes_pncp` identifica a esfera de cada órgão.

Esclarecimento registrado em 06/12/2026. Os dados, o modelo e o dicionário de dados não foram alterados: o texto passou a descrever com precisão o que a base contém.

## Tecnologias

* PostgreSQL
* SQL
* Metabase (dashboard) e Docker
* API de Dados Abertos do Compras.gov.br
* GitHub
* Markdown

## Estrutura

* `docs/` — Documentação
* `codigo/` — Scripts utilizados no projeto
* `codigo/dashboard/` — View base e consultas de cada painel do dashboard

## Modelagem conceitual
<img width="1415" height="809" alt="DER_Compras Públicas" src="https://github.com/user-attachments/assets/5593468c-7859-4945-bd93-91f07fd8051d" />

O modelo foi estruturado a partir da análise exploratória dos dados da API de compras públicas.

## Fonte dos Dados

Os dados utilizados como base para a modelagem conceitual e relacional deste projeto foram extraídos do Portal de Dados Abertos do Governo Federal (Compras.gov.br / PNCP), focando nas contratações e itens consolidados.

* **Repositório oficial de dados:** [API de Dados Abertos do Compras.gov.br](https://dadosabertos.compras.gov.br/swagger-ui/index.html)
* **Arquivos utilizados:** [`itens_consolidado.csv` (~2,2 GB)](https://drive.google.com/file/d/1v6PT_Fw1UrCvWGsjWfjgIWxY1nN4TXmG/view?usp=drivesdk)

## Dashboard

O dashboard foi construído no **Metabase** sobre o banco PostgreSQL, com um filtro de município e painéis que respondem às 12 perguntas do projeto, além de dois painéis sobre o tema (concentração de fornecedores e valor estimado versus contratado).

* Documentação, como reproduzir e limitações: [`docs/dashboard.md`](docs/dashboard.md)
* View base e consultas de cada painel: [`codigo/dashboard/`](codigo/dashboard/)
* Capturas de tela: `docs/img/`

### Limitações dos dados

* Os dados de **2025 estão incompletos** (cerca de metade do ano).
* Muitos **códigos de catálogo são genéricos** e agrupam itens diferentes, o que pode gerar diferenças de preço muito altas sem indicar sobrepreço.
* A base **mistura esferas de governo**, como descrito em *Escopo e esclarecimento*.

## Status

Em desenvolvimento.

## LOGS

* *14-09-2026* - foi inserido os códigos utilizado na extração de dados do compras.gov.br de maneira bem comentada.
* *06-12-2026* - criado o dashboard no Metabase, com a view `vw_precos_limpa` e as consultas de cada painel em `codigo/dashboard/`; esclarecido o escopo dos dados.

## DADOS

Os arquivos CSV são grandes (~400 MB) e ultrapassam o limite do GitHub, por isso estão hospedados no Google Drive:

🔗 [Baixar os dados no Google Drive](https://drive.google.com/drive/folders/1uB66dVWEF_OP5Q7iazDXkMDhjmTQ85Gk?usp=drive_link)

Arquivos disponíveis:

* `contratacoes_2023.csv`
* `contratacoes_2024.csv`
* `contratacoes_2025.csv`
* `itens_contratacoes_2023.csv`
* `Itens_contratacoes_2024.csv`
* `Itens_contratacoes_2025.csv`

## Dump do Banco de Dados

O backup completo do banco de dados, contendo a estrutura e os dados importados.

* **Arquivo:** banco_compras_publicas.sql
* **Formato:** SQL (Plain)
* **Tamanho:** aproximadamente 2,8 GB
* **Link do Dump:** [Google Drive](https://drive.google.com/file/d/17t92u3nogQGu2oqnwKI-XQQuv8ZIAqcq/view?usp=drive_link)

## Normalização (3FN)

O script [`database/normalizacao_3fn.sql`](database/normalizacao_3fn.sql) transforma as duas tabelas do dump (`contratacoes_pncp` e `itens_pncp`) em 23 tabelas na Terceira Forma Normal, criadas no schema `compras`. As tabelas originais, no schema `public`, não são alteradas.

### O que o script faz

* Remove as linhas duplicadas do dump (de 727.645 para 669.542 contratações).
* Separa em tabelas próprias os dados que se repetiam: órgão, unidade, município, fornecedor, item de catálogo, PDM e os pares código/nome (modalidade, modo de disputa, amparo legal etc.).
* Declara as chaves primárias, as chaves estrangeiras e as chaves candidatas (`UNIQUE`).
* Cria a view `compras.vw_item_completo`, que junta tudo de volta em uma tabela larga para consulta.

### Como executar

1. Restaure o dump acima em um banco PostgreSQL (versão 17 ou 18).
2. Rode o script nesse banco:

```
psql -U postgres -h localhost -d nome_do_banco -v ON_ERROR_STOP=1 -f database/normalizacao_3fn.sql
```

Também é possível abrir o arquivo no Query Tool do pgAdmin e apertar F5. A execução leva cerca de 20 minutos. O script roda em uma única transação e pode ser executado mais de uma vez: ele apaga e recria o schema `compras`.

### Observações

* Os itens sem contratação correspondente no dump (405.345 linhas) não são carregados.
* Os valores totais informados pelo órgão foram mantidos, porque em parte das linhas eles diferem do valor calculado (quantidade × valor unitário).
* O dashboard consulta as tabelas originais do schema `public` por meio da view `vw_precos_limpa`, e não o schema normalizado `compras`.
