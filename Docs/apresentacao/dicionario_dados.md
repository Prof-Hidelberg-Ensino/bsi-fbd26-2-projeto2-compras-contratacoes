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
