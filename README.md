# Projeto de Banco de Dados — Compras Públicas

Projeto da disciplina de **Fundamentos de Banco de Dados — 2026.2**.

## Equipe

* Jeferson
* Samuel
* Renally
* Henrique
* Kauan

## Tema

**concentração de fornecedores e diferenças entre valores estimados e contratados nas compras públicas municipais**

## Objetivo

Desenvolver um banco de dados relacional a partir de dados reais de compras públicas, utilizando a API de Dados Abertos do Compras.gov.br.

Os dados serão analisados, modelados e implementados utilizando **PostgreSQL**.

## Tecnologias

* PostgreSQL
* SQL
* API de Dados Abertos do Compras.gov.br
* GitHub
* Markdown

## Estrutura

* `docs/` — Documentação
* `codigo/` — Scripts utilizados no projeto

## Modelagem conceitual
<img width="3349" height="6365" alt="Modelagem conceitual -- (6 entidades)" src="https://github.com/user-attachments/assets/895eb0b6-d0f0-4fcf-9814-ab0edee0bc65" />

 O modelo foi estruturado a parti da análise exploratória dos dados da API de compras públicas. 

## 📊 Fonte dos Dados
Os dados utilizados como base para a modelagem conceitual e relacional deste projeto foram extraídos do Portal de Dados Abertos do Governo Federal (Compras.gov.br / PNCP), focando nas contratações e itens consolidados.

*Repositório oficial de dados:** [ https://dadosabertos.compras.gov.br/swagger-ui/index.html?utm_source=chatgpt.com#/ })
*Arquivos utilizados:** `itens_consolidado.csv` (~2.2 GB) [ https://drive.google.com/file/d/1v6PT_Fw1UrCvWGsjWfjgIWxY1nN4TXmG/view?usp=drivesdk  ]

## Status

 Em desenvolvimento.


## LOGS

* *14-09-2026* - foi inserido os códigos utilizado na extração de dados do compras.gov.br de maneira bem comentada.

## DADOS
*Os arquivos CSV são grandes (~400 MB) e ultrapassam o limite do GitHub,
*por isso estão hospedados no Google Drive:

🔗 [Baixar os dados no Google Drive](https://drive.google.com/drive/folders/1uB66dVWEF_OP5Q7iazDXkMDhjmTQ85Gk?usp=drive_link)

*Arquivos disponíveis:
- `contratacoes_2023.csv`
-  `contratacoes_2024.csv`
- `contratacoes_2025.csv`

- `itens_contratacoes_2023.csv`
-  `Itens_contratacoes_2024.csv`
- `Itens_contratacoes_2025.csv`
