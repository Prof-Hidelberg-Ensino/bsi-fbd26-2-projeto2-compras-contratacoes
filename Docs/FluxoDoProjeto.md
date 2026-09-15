# Fluxo do Projeto

## 1. Identificação e descrição da fonte

### Fonte

* **Portal Nacional de Contratações Públicas (PNCP)**
* **API de Dados Abertos de Compras Públicas**
* [Documentação da API](https://dadosabertos.compras.gov.br/swagger-ui/index.html)

### Forma de obtenção

* Dados disponibilizados por meio de **API e arquivos CSV**.
* Coleta dos dados referentes às contratações públicas municipais.
* Período analisado: **2023 a 2025**.
* Municípios de interesse:

  * Serra Talhada
  * Santa Cruz da Baixa Verde
  * Triunfo
  * Betânia
  * Calumbi
  * Flores

### Análise preliminar dos arquivos/endpoints

* Arquivos de **contratações**:

  * identificação da contratação;
  * órgão público;
  * município;
  * modalidade;
  * objeto;
  * situação;
  * valores;
  * datas.
* Arquivos de **itens das contratações**:

  * identificação do item;
  * descrição;
  * código do catálogo;
  * unidade de medida;
  * quantidade;
  * valor unitário estimado;
  * valor unitário praticado;
  * fornecedor.
* Relação principal dos dados:

```text
Órgão Público
      ↓
Contratação
      ↓
Item
      ↓
Fornecedor
      ↓
Preço praticado
```

### Dicionário inicial dos dados

* **Órgão Público:** CNPJ, razão social, esfera e poder.
* **Município:** código IBGE, nome e UF.
* **Contratação:** identificador, ano, modalidade, objeto e valores.
* **Item:** descrição, código, unidade e quantidade.
* **Fornecedor:** identificação e nome.
* **Resultado:** quantidade, valor unitário e valor total.

---

## 2. Análise preliminar

### Problemas encontrados nos dados

* Existência de **valores ausentes**, principalmente em informações de resultado e fornecedor.
* Presença de **registros duplicados** nos arquivos de itens.
* Diferenças entre o **ano da contratação** e as datas de inclusão/publicação.
* Descrições semelhantes de produtos podem representar itens diferentes.
* Necessidade de considerar a **unidade de medida** na comparação dos preços.
* Nem todas as contratações possuem resultado ou fornecedor registrado.

### Identificação preliminar das entidades

```text
┌─────────────────┐
│    MUNICÍPIO    │
└────────┬────────┘
         │
         ↓
┌─────────────────┐
│  ÓRGÃO PÚBLICO  │
└────────┬────────┘
         │
         ↓
┌─────────────────┐
│   CONTRATAÇÃO   │
└────────┬────────┘
         │
         ↓
┌─────────────────┐
│      ITEM       │
└────────┬────────┘
         │
         ↓
┌─────────────────┐
│   FORNECEDOR    │
└────────┬────────┘
         │
         ↓
┌─────────────────┐
│     RESULTADO   │
│  / PREÇO        │
└─────────────────┘
```

---

## 3. Definição de subtema

### Três possíveis subtemas

#### 3.1 Comparação de preços entre fornecedores

* Comparar o preço do mesmo item entre diferentes fornecedores.
* Identificar menor, maior e preço médio.
* Identificar diferenças percentuais entre os preços.

#### 3.2 Evolução dos preços ao longo dos anos

* Comparar os preços dos mesmos itens em 2023, 2024 e 2025.
* Identificar aumentos e reduções.
* Analisar a variação dos preços ao longo do tempo.

#### 3.3 Comparação de preços entre municípios

* Comparar quanto diferentes municípios pagam pelo mesmo item.
* Identificar municípios com menores e maiores preços.
* Verificar se fornecedores diferentes praticam preços diferentes em cada município.

---

### Subtema escolhido

> **Análise comparativa de preços praticados por fornecedores em contratos públicos municipais.**

### Justificativa da escolha

* Utiliza diretamente os dados de **itens, fornecedores, municípios e preços** disponíveis na fonte.
* Permite identificar **diferenças de preços** para produtos ou serviços semelhantes.
* Possibilita analisar fornecedores que atuam em diferentes municípios.
* Pode auxiliar na identificação de **preços fora do padrão**.
* Está diretamente relacionado ao objetivo do projeto de propor um banco de dados para mapear itens de compras e contratações públicas.

---

## Perguntas que o banco de dados deverá responder

1. Qual é o preço médio de determinado item?
2. Qual fornecedor praticou o menor preço?
3. Qual fornecedor praticou o maior preço?
4. Qual a diferença percentual entre o menor e o maior preço?
5. Quais itens apresentam as maiores diferenças de preços?
6. Quais fornecedores fornecem o mesmo item para diferentes municípios?
7. Um mesmo fornecedor pratica preços diferentes para o mesmo item?
8. Quais municípios pagam os maiores preços?
9. Quais municípios conseguem os menores preços?
10. Como os preços dos itens variaram entre 2023 e 2025?
11. Quais fornecedores possuem maior número de contratos?
12. Quais itens apresentam preços muito acima ou abaixo da média?

---

## Resultado esperado

```text
       DADOS DO PNCP
             ↓
      Coleta dos dados
             ↓
       Limpeza dos dados
             ↓
      Padronização dos itens
             ↓
       Banco de dados
             ↓
   ┌─────────┼─────────┐
   ↓         ↓         ↓
Fornecedores Municípios Itens
   │         │         │
   └─────────┼─────────┘
             ↓
     Comparação de preços
             ↓
      Análise dos resultados
             ↓
   Identificação de diferenças
             ↓
      Panorama das compras
      públicas municipais
```
