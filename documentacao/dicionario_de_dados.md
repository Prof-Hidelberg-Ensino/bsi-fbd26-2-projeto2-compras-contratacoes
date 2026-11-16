
# Dicionário de Dados — Projeto PNCP

## 1. MUNICIPIO

| Atributo | Tipo de dado | Chave | Obrigatório | Descrição |
|---|---|---|---|---|
| ID_Municipio | BIGINT | PK | Sim | Identificador interno do município. |
| Nome | VARCHAR(100) | — | Sim | Nome do município. |
| UF | CHAR(2) | — | Sim | Sigla do estado ao qual o município pertence. |
| Codigo_IBGE | VARCHAR(7) | — | Sim | Código oficial do município no IBGE. |

## 2. ORGAO_PUBLICO

| Atributo | Tipo de dado | Chave | Obrigatório | Descrição |
|---|---|---|---|---|
| ID_Orgao | BIGINT | PK | Sim | Identificador interno do órgão público. |
| CNPJ_Orgao | VARCHAR(14) | — | Não | CNPJ do órgão público. |
| Codigo_Unidade | VARCHAR(30) | — | Sim | Código da unidade administrativa. |
| Nome_Orgao | VARCHAR(200) | — | Sim | Nome do órgão público. |
| ID_Municipio | BIGINT | FK | Sim | Identificador do município ao qual o órgão pertence. |

## 3. CATALOGO_ITEM

| Atributo | Tipo de dado | Chave | Obrigatório | Descrição |
|---|---|---|---|---|
| Codigo_Item_Catalogo | VARCHAR(50) | PK | Sim | Código identificador do item no catálogo. |
| Material_ou_Servico | VARCHAR(20) | — | Sim | Indica se o item corresponde a material ou serviço. |
| Material_ou_Servico_Nome | VARCHAR(150) | — | Sim | Nome ou classificação do material ou serviço. |
| Codigo_PDM | VARCHAR(50) | — | Não | Código do Padrão Descritivo de Materiais, quando aplicável. |
| Codigo_NCM | VARCHAR(20) | — | Não | Código da Nomenclatura Comum do Mercosul, quando aplicável. |

## 4. CONTRATACAO

| Atributo | Tipo de dado | Chave | Obrigatório | Descrição |
|---|---|---|---|---|
| ID_Compra | BIGINT | PK | Sim | Identificador interno da contratação. |
| ID_Contratacao_PNCP | VARCHAR(100) | — | Não | Identificador da contratação no PNCP. |
| Numero_Controle_PNCP | VARCHAR(60) | — | Sim | Número de controle da contratação no PNCP. |
| Codigo_Unidade | VARCHAR(30) | — | Sim | Código da unidade responsável pela contratação, preservado conforme o dado de origem. |
| ID_Orgao | BIGINT | FK | Sim | Identificador do órgão público responsável pela contratação. |

## 5. FORNECEDOR

| Atributo | Tipo de dado | Chave | Obrigatório | Descrição |
|---|---|---|---|---|
| Codigo_Fornecedor | VARCHAR(20) | PK | Sim | Código identificador do fornecedor. |
| Nome_Fornecedor | VARCHAR(200) | — | Sim | Nome ou razão social do fornecedor. |

## 6. ITEM_CONTRATACAO

| Atributo | Tipo de dado | Chave | Obrigatório | Descrição |
|---|---|---|---|---|
| ID_Compra_Item | BIGINT | PK | Sim | Identificador do item da contratação. |
| ID_Compra | BIGINT | FK | Sim | Identificador da contratação à qual o item pertence. |
| Codigo_Item_Catalogo | VARCHAR(50) | FK | Sim | Código do item correspondente no catálogo. |
| Codigo_Fornecedor | VARCHAR(20) | FK | Não | Código do fornecedor vencedor do item, quando houver resultado. |
| Descricao_Resumida | TEXT | — | Sim | Descrição resumida do item contratado. |
| Quantidade | NUMERIC(15,4) | — | Sim | Quantidade prevista ou solicitada para o item. |
| Valor_Unitario_Estimado | NUMERIC(15,4) | — | Não | Valor unitário estimado para o item. |
| Valor_Total | NUMERIC(15,2) | — | Não | Valor total do item conforme informado na fonte de dados. |
| Quantidade_Resultado | NUMERIC(15,4) | — | Não | Quantidade correspondente ao resultado homologado. |
| Valor_Unitario_Resultado | NUMERIC(15,4) | — | Não | Valor unitário registrado no resultado homologado. |
| Valor_Total_Resultado | NUMERIC(15,2) | — | Não | Valor total correspondente ao resultado homologado. |
| Situacao | VARCHAR(50) | — | Não | Situação do resultado do item. |
| Data_Resultado | DATE | — | Não | Data de registro do resultado do item. |

---

## 7. Legenda

- **PK (Primary Key):** chave primária, utilizada para identificar unicamente cada registro de uma tabela.
- **FK (Foreign Key):** chave estrangeira, utilizada para estabelecer o relacionamento entre tabelas.
- **BIGINT:** tipo numérico inteiro de grande capacidade.
- **VARCHAR:** tipo de texto com tamanho variável.
- **CHAR:** tipo de texto com tamanho fixo.
- **TEXT:** tipo de texto para conteúdos maiores.
- **NUMERIC:** tipo numérico com precisão decimal.
- **DATE:** tipo utilizado para armazenar datas.

## 8. Observações

1. Os tipos de dados e tamanhos apresentados são propostas iniciais e deverão ser conferidos com os dados disponibilizados pela API do PNCP.
2. O atributo Codigo_Unidade foi mantido nas tabelas ORGAO_PUBLICO e CONTRATACAO para preservar a informação original da fonte de dados. Sua possível redundância deverá ser avaliada durante a normalização.
3. O atributo Valor_Total foi mantido em ITEM_CONTRATACAO para preservar o valor informado pela fonte de dados, mesmo que possa ser calculado a partir da quantidade e do valor unitário.
4. O modelo considera apenas o fornecedor vencedor de cada item, não registrando os demais fornecedores participantes.
5. Os atributos relacionados ao resultado do relacionamento FORNECE foram incorporados à tabela ITEM_CONTRATACAO, considerando que cada item poderá possuir, no máximo, um fornecedor vencedor.
6. Os campos relacionados ao resultado poderão permanecer sem preenchimento quando ainda não houver fornecedor vencedor ou resultado registrado.
