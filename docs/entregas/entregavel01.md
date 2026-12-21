# Projeto 02: Compras e Contratações Públicas (Petrolina)

**Disciplina:** Fundamentos de Banco de Dados (FBD), UAST/BSI, 2026.2, 2ª VA, Entregável 01
**Subtema:** análise comparativa de preços praticados por fornecedores em contratos públicos
**Fonte dos dados:** Portal de Dados Abertos do Governo Federal (Compras.gov.br / PNCP)
**Equipe:** Jeferson, Pedro Henrique, Filipe Kauan, Samuel da Silva e Renally

Este documento descreve as alterações feitas no DER, o projeto lógico do banco (modelo relacional, dicionário de dados e normalização), os scripts SQL de criação das tabelas e a localização do dump do banco de dados populado.

## Alterações feitas no DER

![DER atualizado](../modelagem/DER.png) <!-- [ALTERADO 2026-12 reorganização: caminho atualizado de Docs/DER.png] -->

Alterações em relação ao DER conceitual inicial, feitas a partir da implementação no banco e das observações do professor:

1. **Município:** o atributo `Código IBGE` passou a ser a chave primária (`codigo_ibge`), no lugar de um `ID_Município` separado.
2. **Órgão Público:** foram adicionados `esfera` e `poder`, porque os dados misturam órgãos federais, estaduais e municipais. O atributo `Nome_Orgão` virou `razao_social` e `nome_unidade`. A chave é `codigo_unidade`, porque um mesmo CNPJ pode ter várias unidades compradoras.
3. **Contratação:** foram adicionados `ano`, `modalidade`, `objeto_compra`, `situacao`, `valor_total_estimado`, `valor_total_homologado` e `data_publicacao`. Com a data, as perguntas sobre variação de preços entre 2023 e 2025 deixam de depender só da data do resultado. A chave estrangeira para o órgão passou de `CNPJ_Órgão` para `codigo_unidade`.
4. **Item da Contratação:** foi adicionada a `unidade_medida`, necessária para não comparar unidades diferentes (caixa, unidade, quilo). O atributo `Valor_Total` foi retirado, porque é derivado (quantidade multiplicada pelo valor unitário).
5. **Catálogo de Item:** passou a ter `material_ou_servico_nome`, além de PDM e NCM. As cardinalidades de "Padroniza" foram corrigidas: (1,1) do lado do catálogo e (0,n) do lado do item.
6. **Fornecedor:** foi removida a ligação com o relacionamento "Contém". Foi criado o relacionamento **"Fornece"** (N:N) entre Item da Contratação e Fornecedor, com os atributos `quantidade_resultado`, `valor_unitario_resultado`, `valor_total_resultado`, `situacao_item` e `data_resultado`. Ele é implementado pela tabela `resultado_item`.

## Projeto lógico

### Modelo relacional

Notação: **PK** = chave primária, **FK** = chave estrangeira, **UK** = chave candidata alternativa (`UNIQUE`).

```
municipio        (codigo_ibge PK, nome, uf)
orgao            (codigo_unidade PK, cnpj_orgao, razao_social, nome_unidade, esfera, poder,
                  codigo_ibge FK -> municipio)
fornecedor       (codigo_fornecedor PK, nome_fornecedor)
catalogo_item    (codigo_item_catalogo PK, material_ou_servico, material_ou_servico_nome,
                  codigo_pdm, codigo_ncm)
contratacao      (id_compra PK, numero_controle_pncp UK, ano, modalidade, objeto_compra, situacao,
                  valor_total_estimado, valor_total_homologado, data_publicacao,
                  codigo_unidade FK -> orgao)
item_contratacao (id_compra_item PK, (id_compra, numero_item_pncp) UK, numero_item_pncp,
                  descricao_resumida, unidade_medida, quantidade, valor_unitario_estimado,
                  id_compra FK -> contratacao,
                  codigo_item_catalogo FK -> catalogo_item)
resultado_item   ((id_compra_item, codigo_fornecedor) PK, quantidade_resultado,
                  valor_unitario_resultado, valor_total_resultado, situacao_item, data_resultado,
                  id_compra_item FK -> item_contratacao,
                  codigo_fornecedor FK -> fornecedor)
```

### Relacionamentos e cardinalidades

| Relacionamento | Cardinalidade | Implementação |
|---|---|---|
| Município contém Órgão Público | 1 : N | `orgao.codigo_ibge` referencia `municipio` |
| Órgão Público realiza Contratação | 1 : N | `contratacao.codigo_unidade` referencia `orgao` |
| Contratação possui Item | 1 : N | `item_contratacao.id_compra` referencia `contratacao` |
| Catálogo padroniza Item | 1 : N | `item_contratacao.codigo_item_catalogo` referencia `catalogo_item` |
| Item é fornecido por Fornecedor | N : N | tabela associativa `resultado_item` (guarda o preço praticado) |

Um item pode existir sem resultado (por exemplo, licitação em andamento ou cancelada), por isso o lado do resultado é opcional.

### Chaves candidatas

- **`contratacao`:** `id_compra` e `numero_controle_pncp` identificam a contratação. `id_compra` é a chave primária e `numero_controle_pncp` é declarada `UNIQUE`.
- **`item_contratacao`:** `id_compra_item` e o par (`id_compra`, `numero_item_pncp`) identificam o item. `id_compra_item` é a chave primária e o par é declarado `UNIQUE`.

### Dicionário de dados

#### municipio

| Coluna | Tipo | Nulo? | Chave | Descrição |
|---|---|---|---|---|
| codigo_ibge | text | Não | PK | Código IBGE do município |
| nome | text | Sim | | Nome do município |
| uf | char(2) | Sim | | Sigla da unidade da federação |

#### orgao

| Coluna | Tipo | Nulo? | Chave | Descrição |
|---|---|---|---|---|
| codigo_unidade | text | Não | PK | Código da unidade compradora no PNCP |
| cnpj_orgao | text | Sim | | CNPJ do órgão (14 dígitos, com zeros à esquerda) |
| razao_social | text | Sim | | Razão social do órgão |
| nome_unidade | text | Sim | | Nome da unidade compradora |
| esfera | text | Sim | | Esfera do órgão conforme o PNCP (ex.: F = federal) |
| poder | text | Sim | | Poder do órgão conforme o PNCP (ex.: E = executivo) |
| codigo_ibge | text | Sim | FK | Município onde a unidade está localizada |

#### fornecedor

| Coluna | Tipo | Nulo? | Chave | Descrição |
|---|---|---|---|---|
| codigo_fornecedor | text | Não | PK | Documento (CPF ou CNPJ) do fornecedor |
| nome_fornecedor | text | Sim | | Nome do fornecedor |

#### catalogo_item

| Coluna | Tipo | Nulo? | Chave | Descrição |
|---|---|---|---|---|
| codigo_item_catalogo | text | Não | PK | Código do item no catálogo; identifica o mesmo produto ou serviço entre compras |
| material_ou_servico | char(1) | Sim | | Indica se o item é material ou serviço (ex.: M) |
| material_ou_servico_nome | text | Sim | | Nome do tipo (ex.: Material) |
| codigo_pdm | text | Sim | | Código do PDM (Padrão Descritivo de Materiais) |
| codigo_ncm | text | Sim | | Código NCM (Nomenclatura Comum do Mercosul) |

#### contratacao

| Coluna | Tipo | Nulo? | Chave | Descrição |
|---|---|---|---|---|
| id_compra | text | Não | PK | Identificador da compra |
| numero_controle_pncp | text | Sim | UK | Número de controle da contratação no PNCP |
| ano | int | Sim | | Ano da compra |
| modalidade | text | Sim | | Modalidade da contratação |
| objeto_compra | text | Sim | | Descrição do objeto da compra |
| situacao | text | Sim | | Situação da contratação |
| valor_total_estimado | numeric(18,2) | Sim | | Valor total estimado |
| valor_total_homologado | numeric(18,2) | Sim | | Valor total homologado |
| data_publicacao | timestamp | Sim | | Data de publicação |
| codigo_unidade | text | Sim | FK | Órgão que realizou a contratação |

#### item_contratacao

| Coluna | Tipo | Nulo? | Chave | Descrição |
|---|---|---|---|---|
| id_compra_item | text | Não | PK | Identificador do item da compra |
| id_compra | text | Sim | FK, UK | Contratação à qual o item pertence |
| numero_item_pncp | int | Sim | UK | Número do item dentro da contratação |
| descricao_resumida | text | Sim | | Descrição resumida do item |
| codigo_item_catalogo | text | Sim | FK | Item correspondente no catálogo |
| unidade_medida | text | Sim | | Unidade de medida (ex.: Unidade) |
| quantidade | numeric(18,4) | Sim | | Quantidade solicitada |
| valor_unitario_estimado | numeric(18,4) | Sim | | Preço unitário estimado |

#### resultado_item

| Coluna | Tipo | Nulo? | Chave | Descrição |
|---|---|---|---|---|
| id_compra_item | text | Não | PK, FK | Item que recebeu o resultado |
| codigo_fornecedor | text | Não | PK, FK | Fornecedor do resultado |
| quantidade_resultado | numeric(18,4) | Sim | | Quantidade homologada |
| valor_unitario_resultado | numeric(18,4) | Sim | | Preço unitário praticado |
| valor_total_resultado | numeric(18,4) | Sim | | Valor total do resultado |
| situacao_item | text | Sim | | Situação do item (ex.: Em andamento) |
| data_resultado | timestamp | Sim | | Data do resultado |

### Observações sobre os dados

- Os dados carregados são de compras realizadas em Petrolina (PE, código IBGE 2611101). Os órgãos compradores encontrados são federais (esfera `F`), como Embrapa, Univasf, IF Sertão e Codevasf, e não prefeituras.
- A `esfera` é um dado informado em cada compra e às vezes vem em branco (`N`), por isso o órgão guarda a esfera mais frequente.
- A view `vw_preco` descarta resultados com preço zero (propostas ainda sem valor) e itens sem código de catálogo.
- Para comparar preços, o mesmo item deve ser comparado na mesma `unidade_medida`.

## Normalização

- **1FN:** todas as colunas guardam valores atômicos, sem grupos repetidos. Cada tabela tem chave primária.
- **2FN:** as tabelas com chave simples já estão em 2FN. Em `resultado_item`, cuja chave é composta por (`id_compra_item`, `codigo_fornecedor`), quantidade, preço, situação e data dependem do par completo, e não de só uma das partes.
- **3FN:** os atributos dependem apenas da chave. Havia uma dependência transitiva: `material_ou_servico` dependia do código do catálogo, e não do item. Por isso a coluna foi movida de `item_contratacao` para `catalogo_item`. O mesmo vale para o município do órgão, que fica em `municipio`, e para o fornecedor, que fica em `fornecedor`.

## Scripts SQL de criação das tabelas

```sql
-- =====================================================================
-- Esquema: compras públicas (dados do PNCP)
-- Banco: PostgreSQL 18
-- Ordem de execução: de cima para baixo (as tabelas dependem das anteriores)
-- =====================================================================

-- 1. MUNICÍPIO
CREATE TABLE public.municipio (
  codigo_ibge text PRIMARY KEY,
  nome        text,
  uf          char(2)
);

-- 2. ÓRGÃO PÚBLICO (pertence a um município)
--    esfera e poder vêm do PNCP (ex.: F = federal, E = executivo)
CREATE TABLE public.orgao (
  codigo_unidade text PRIMARY KEY,
  cnpj_orgao     text,
  razao_social   text,
  nome_unidade   text,
  esfera         text,
  poder          text,
  codigo_ibge    text REFERENCES public.municipio(codigo_ibge)
);

-- 3. FORNECEDOR
CREATE TABLE public.fornecedor (
  codigo_fornecedor text PRIMARY KEY,
  nome_fornecedor   text
);

-- 4. CATÁLOGO DE ITENS (padroniza o mesmo produto/serviço entre compras)
CREATE TABLE public.catalogo_item (
  codigo_item_catalogo     text PRIMARY KEY,
  material_ou_servico      char(1),
  material_ou_servico_nome text,
  codigo_pdm               text,
  codigo_ncm               text
);

-- 5. CONTRATAÇÃO (realizada por um órgão)
--    Chave primária: id_compra. Chave candidata alternativa: numero_controle_pncp
CREATE TABLE public.contratacao (
  id_compra              text PRIMARY KEY,
  numero_controle_pncp   text,
  ano                    int,
  modalidade             text,
  objeto_compra          text,
  situacao               text,
  valor_total_estimado   numeric(18,2),
  valor_total_homologado numeric(18,2),
  data_publicacao        timestamp,
  codigo_unidade         text REFERENCES public.orgao(codigo_unidade),
  CONSTRAINT uq_contratacao_pncp UNIQUE (numero_controle_pncp)
);

-- 6. ITEM DA CONTRATAÇÃO (pertence a uma contratação e a um item do catálogo)
--    Chave primária: id_compra_item. Chave candidata alternativa: (id_compra, numero_item_pncp)
CREATE TABLE public.item_contratacao (
  id_compra_item          text PRIMARY KEY,
  id_compra               text REFERENCES public.contratacao(id_compra),
  numero_item_pncp        int,
  descricao_resumida      text,
  codigo_item_catalogo    text,
  unidade_medida          text,
  quantidade              numeric(18,4),
  valor_unitario_estimado numeric(18,4),
  CONSTRAINT fk_item_catalogo
    FOREIGN KEY (codigo_item_catalogo) REFERENCES public.catalogo_item(codigo_item_catalogo),
  CONSTRAINT uq_item_compra_numero UNIQUE (id_compra, numero_item_pncp)
);

-- 7. RESULTADO DO ITEM (relação N para N entre item e fornecedor)
--    Guarda o preço efetivamente praticado
CREATE TABLE public.resultado_item (
  id_compra_item           text REFERENCES public.item_contratacao(id_compra_item),
  codigo_fornecedor        text REFERENCES public.fornecedor(codigo_fornecedor),
  quantidade_resultado     numeric(18,4),
  valor_unitario_resultado numeric(18,4),
  valor_total_resultado    numeric(18,4),
  situacao_item            text,
  data_resultado           timestamp,
  PRIMARY KEY (id_compra_item, codigo_fornecedor)
);

-- =====================================================================
-- ÍNDICES (aceleram junções e filtros das consultas)
-- =====================================================================
CREATE INDEX idx_item_catalogo    ON public.item_contratacao (codigo_item_catalogo);
CREATE INDEX idx_item_compra      ON public.item_contratacao (id_compra);
CREATE INDEX idx_resultado_forn   ON public.resultado_item (codigo_fornecedor);
CREATE INDEX idx_contratacao_unid ON public.contratacao (codigo_unidade);
CREATE INDEX idx_contratacao_ano  ON public.contratacao (ano);
CREATE INDEX idx_orgao_municipio  ON public.orgao (codigo_ibge);

-- =====================================================================
-- VIEW usada nas consultas das perguntas do trabalho
-- Descarta preços zerados e itens sem código de catálogo
-- =====================================================================
CREATE VIEW public.vw_preco AS
SELECT r.id_compra_item, i.codigo_item_catalogo, i.descricao_resumida,
       i.unidade_medida, r.codigo_fornecedor, f.nome_fornecedor,
       r.valor_unitario_resultado AS preco, r.quantidade_resultado,
       c.id_compra, c.ano, m.codigo_ibge, m.nome AS municipio
FROM public.resultado_item r
JOIN public.item_contratacao i ON i.id_compra_item = r.id_compra_item
JOIN public.fornecedor f       ON f.codigo_fornecedor = r.codigo_fornecedor
JOIN public.contratacao c      ON c.id_compra = i.id_compra
JOIN public.orgao o            ON o.codigo_unidade = c.codigo_unidade
JOIN public.municipio m        ON m.codigo_ibge = o.codigo_ibge
WHERE r.valor_unitario_resultado > 0
  AND i.codigo_item_catalogo IS NOT NULL;
```

## Dump do banco de dados

- **Nome do arquivo:** `dump_compras_petrolina.sql`
- **Local:** pasta `data/dump/` deste repositório (`data/dump/dump_compras_petrolina.sql`) <!-- [ALTERADO 2026-12 reorganização: dump/ movido para data/dump/] -->
- **Conteúdo:** estrutura (tabelas, índices e a view `vw_preco`) e os dados carregados das 7 tabelas, gerado com `pg_dump` (PostgreSQL 18) em formato texto.

Para restaurar em um banco vazio:

```
psql -U postgres -c "CREATE DATABASE db_compras"
psql -U postgres -d db_compras -f data/dump/dump_compras_petrolina.sql
```
