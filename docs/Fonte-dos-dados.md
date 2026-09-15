# Fonte dos Dados

## 1. Origem dos dados

Os dados utilizados neste projeto foram obtidos por meio da **API Compras.gov.br – Dados Abertos**, disponibilizada pelo Governo Federal.

A API disponibiliza dados relacionados às compras e contratações públicas, permitindo a consulta de informações por meio de diferentes módulos e endpoints.

A documentação da API está disponível no Swagger:

https://dadosabertos.compras.gov.br/swagger-ui/index.html

## 2. Módulo utilizado

Para o desenvolvimento deste projeto foi utilizado o:

**Módulo 07 — CONTRATAÇÕES**

Esse módulo disponibiliza informações sobre contratações realizadas de acordo com a Lei nº 14.133/2021.

A escolha desse módulo ocorreu porque os dados disponibilizados estão relacionados diretamente ao tema do projeto, permitindo analisar informações sobre contratações públicas, órgãos, modalidades, valores e itens.

## 3. Endpoints utilizados

Foram utilizados os três primeiros endpoints disponibilizados no Módulo 07 — CONTRATAÇÕES:

### 3.1 Consultar Contratações

**Endpoint:**

`/modulo-contratacoes/1_consultarContratacoes_PNCP_14133`

Utilizado para obter os dados gerais das contratações públicas.

Entre as informações obtidas estão dados relacionados à identificação da contratação, órgão responsável, modalidade, objeto, valores e datas.

### 3.2 Consultar Itens das Contratações

**Endpoint:**

`/modulo-contratacoes/2_consultarItensContratacoes_PNCP_14133`

Utilizado para obter os itens relacionados às contratações.

Esses dados permitem detalhar os produtos ou serviços presentes nas contratações analisadas.

### 3.3 Consultar Resultado dos Itens das Contratações

**Endpoint:**

`/modulo-contratacoes/3_consultarResultadoItensContratacoes_PNCP_14133`

Utilizado para obter os resultados relacionados aos itens das contratações.

Essas informações permitem complementar os dados das contratações e dos respectivos itens.

## 4. Processo de obtenção dos dados

Os dados foram obtidos por meio de requisições realizadas aos endpoints da API.

Após a consulta, os dados retornados pela API foram tratados e armazenados em arquivos para posterior utilização no banco de dados PostgreSQL.

O processo utilizado foi:

1. Consulta dos endpoints da API;
2. Definição dos parâmetros de consulta;
3. Obtenção dos dados em formato JSON;
4. Tratamento e organização dos dados;
5. Conversão dos dados para arquivos CSV

## 5. Período dos dados

Foram coletados dados referentes ao período entre 2023-2025  para o desenvolvimento do projeto.

Os arquivos utilizados no banco de dados correspondem às consultas realizadas na API durante a etapa de coleta dos dados.

## 6. Utilização dos dados

Os dados coletados serão utilizados para a construção do banco de dados e para a realização das análises propostas pelo projeto.

A partir dos dados de contratações, itens e resultados dos itens, serão realizadas consultas SQL com o objetivo de identificar padrões e informações relevantes sobre as compras públicas analisadas.

## 7. Referência

**API Compras.gov.br — Dados Abertos**

Documentação oficial:

https://dadosabertos.compras.gov.br/swagger-ui/index.html
