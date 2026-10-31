# Relatório de Alterações – Fase 01 para Fase 02

## Projeto da Disciplina – Fundamentos de Banco de Dados

## 1. Introdução

Durante a transição da Fase 01 para a Fase 02 do projeto, foram realizadas algumas modificações e melhorias na pesquisa, na delimitação do tema e na estruturação do banco de dados.

Na primeira fase, o grupo concentrou-se na identificação da fonte de dados, na análise preliminar dos arquivos disponibilizados pelo Portal Nacional de Contratações Públicas (PNCP), na identificação dos possíveis problemas dos dados e na definição do subtema do projeto.

Já na segunda fase, o trabalho avançou para uma definição mais específica do escopo, a organização das entidades e seus relacionamentos e a elaboração do Modelo Entidade-Relacionamento (DER), além do início da construção do dicionário conceitual de dados.

## 2. Principais mudanças entre as fases

### 2.1 Atualização dos municípios analisados

Uma das principais mudanças realizadas entre a primeira e a segunda fase foi a alteração dos municípios considerados na pesquisa.

Inicialmente, na primeira fase, o grupo havia selecionado outros municípios para realizar a análise das contratações públicas(Santa Cruz da Baixa Verde, Serra Talhada,triunfo, Carnaíba). Entretanto, durante a exploração dos arquivos obtidos no Portal Nacional de Contratações Públicas (PNCP), foi identificado que não havia dados suficientes referentes aos municípios inicialmente escolhidos para atender aos objetivos da pesquisa.

Diante dessa limitação, o grupo decidiu atualizar a delimitação geográfica do projeto, selecionando quatro municípios de Pernambuco que apresentaram maior adequação aos dados disponíveis:

- Belo Jardim;
- Caruaru;
- Petrolina;
- Recife.

Essa alteração foi necessária para adequar a pesquisa à disponibilidade dos dados reais, permitindo dar continuidade ao projeto e viabilizar as comparações de preços entre fornecedores e contratações públicas municipais.

### 2.2 Refinamento do subtema

O subtema escolhido na primeira fase foi mantido:

**Análise comparativa de preços praticados por fornecedores em contratos públicos municipais.**

Entretanto, na segunda fase, houve um avanço na definição de como essa análise será realizada.

O projeto passou a concentrar sua estruturação nos dados relacionados a:

- Municípios;
- Órgãos públicos;
- Contratações;
- Itens das contratações;
- Catálogo de itens;
- Fornecedores;
- Resultados e preços praticados.

Com isso, a pesquisa deixou de se concentrar apenas na identificação das informações disponíveis e passou a organizar essas informações em um modelo de banco de dados que permita realizar consultas e comparações.

### 2.3 Desenvolvimento do Modelo Entidade-Relacionamento (DER)

Uma das principais evoluções da segunda fase foi a elaboração do DER, utilizando como referência a análise dos arquivos e dos dados disponibilizados pelo PNCP.

O modelo conceitual foi estruturado com as seguintes entidades:

- **MUNICÍPIO:** representa os municípios relacionados às contratações públicas.
- **ÓRGÃO_PÚBLICO:** armazena informações dos órgãos responsáveis pelas contratações.
- **CONTRATAÇÃO:** representa os processos de compras e contratações públicas.
- **ITEM_CONTRATAÇÃO:** registra os itens pertencentes a cada contratação, incluindo quantidades e valores.
- **CATÁLOGO_ITEM:** organiza a identificação e a padronização dos produtos e serviços.
- **FORNECEDOR:** representa os fornecedores participantes das contratações.

Também foram definidos os relacionamentos entre essas entidades, considerando suas respectivas cardinalidades mínimas e máximas.

O DER permite representar como os dados estão relacionados e estabelece a estrutura necessária para responder às perguntas definidas na primeira fase.

## 3. Relação do DER com as perguntas da primeira fase

As perguntas levantadas na primeira fase foram utilizadas como referência para a construção do modelo conceitual.

A estrutura desenvolvida permite organizar as informações necessárias para responder às seguintes questões:

|Pergunta da Fase 01|Informações relacionadas no DER|
|---|---|
|Qual é o preço médio de determinado item?|Item, resultado e preço praticado.|
|Qual fornecedor praticou o menor preço?|Fornecedor, item e resultado.|
|Qual fornecedor praticou o maior preço?|Fornecedor, item e resultado.|
|Qual a diferença percentual entre o menor e o maior preço?|Valores dos resultados relacionados aos itens.|
|Quais itens apresentam as maiores diferenças de preços?|Item, catálogo e resultados.|
|Quais fornecedores fornecem o mesmo item para diferentes municípios?|Fornecedor, item, contratação e município.|
|Um mesmo fornecedor pratica preços diferentes para o mesmo item?|Fornecedor, item e resultados.|
|Quais municípios pagam os maiores preços?|Município, contratação, item e resultado.|
|Quais municípios conseguem os menores preços?|Município, contratação, item e resultado.|
|Como os preços variaram entre 2023 e 2025?|Ano da contratação, item e resultados.|
|Quais fornecedores possuem maior número de contratos?|Fornecedor, item e contratação.|
|Quais itens apresentam preços muito acima ou abaixo da média?|Catálogo de itens e valores dos resultados.|

Dessa forma, o DER não foi elaborado de maneira isolada. Sua estrutura foi pensada para atender às necessidades identificadas durante a primeira fase do projeto.

É importante destacar que o modelo conceitual fornece a estrutura necessária para realizar essas consultas. Os resultados numéricos serão obtidos posteriormente, por meio da implementação do banco de dados e da execução das consultas.

### 3.1. Como o modelo apresentado responde às perguntas da Fase 01?

O modelo conceitual desenvolvido foi estruturado para atender às perguntas estabelecidas na primeira fase, organizando as informações necessárias para realizar consultas e análises sobre os preços praticados nas contratações públicas municipais.

Isso é possível por meio dos relacionamentos entre as entidades, que permitem cruzar informações de diferentes partes do banco de dados.

A estrutura responde às perguntas da seguinte maneira:

- **Comparação de preços:** o relacionamento `FORNECE`, que conecta as entidades FORNECEDOR e ITEM_CONTRATAÇÃO, possui atributos como `Valor_Unitário_Resultado` e `Valor_Total_Resultado`. Essas informações permitem comparar os preços praticados por diferentes fornecedores para um mesmo item, identificando o menor e o maior valor e calculando médias.

- **Comparação entre municípios:** os relacionamentos `CONTÉM`, `REALIZA` e `POSSUI` permitem acompanhar a ligação entre MUNICÍPIO, ÓRGÃO_PÚBLICO, CONTRATAÇÃO e ITEM_CONTRATAÇÃO, possibilitando identificar os municípios envolvidos e relacionar suas contratações aos respectivos itens e preços.

- **Análise dos fornecedores:** a entidade FORNECEDOR, por meio do relacionamento `FORNECE`, permite identificar quais fornecedores estão associados aos itens das contratações, comparar seus preços e analisar sua participação nas compras públicas.

- **Análise da variação dos preços:** os atributos relacionados ao ano e às datas das contratações, juntamente com os valores registrados no relacionamento `FORNECE`, permitem comparar os preços dos itens ao longo do período de 2023 a 2025.

- **Identificação de diferenças de preços:** o relacionamento `PADRONIZA`, entre ITEM_CONTRATAÇÃO e CATÁLOGO_ITEM, permite associar os itens aos seus respectivos códigos de catálogo, facilitando a identificação de produtos e serviços correspondentes e a comparação de seus valores, considerando também as unidades de medida disponíveis nos dados.

Portanto, o DER estabelece uma estrutura integrada na qual as informações de municípios, órgãos públicos, contratações, itens, fornecedores e preços podem ser relacionadas para responder às questões levantadas na primeira fase.

É importante destacar que o modelo conceitual representa a organização necessária para essas consultas. Os cálculos de médias, diferenças percentuais, rankings e identificação de preços fora do padrão serão realizados posteriormente, por meio da implementação do banco de dados e da execução das consultas.

## 4. Análise e organização dos dados

As observações realizadas na primeira fase também foram consideradas durante a elaboração do modelo.

Entre os problemas identificados nos arquivos originais, destacam-se:

- Registros duplicados nos arquivos de itens das contratações;
- Campos com valores ausentes, principalmente nas informações de fornecedores e resultados;
- Diferenças entre as datas de contratação, inclusão e publicação;
- Descrições semelhantes para produtos e serviços;
- Necessidade de considerar as unidades de medida durante a comparação dos preços;
- Contratações que não possuem informações completas de resultados.

Essas características foram consideradas na definição das entidades e dos relacionamentos, buscando representar os dados de maneira organizada e preservar as informações disponíveis na fonte original.

## 5. Avanços realizados na segunda fase

Até o momento, foram desenvolvidas as seguintes atividades:

1. Revisão das informações levantadas na primeira fase.
2. Atualização da delimitação geográfica da pesquisa para Belo Jardim, Caruaru, Petrolina e Recife.
3. Manutenção e refinamento do subtema escolhido.
4. Identificação e organização das principais entidades do banco de dados.
5. Definição dos relacionamentos entre as entidades.
6. Elaboração do Modelo Entidade-Relacionamento (DER).
7. Definição das cardinalidades mínimas e máximas dos relacionamentos.
8. Verificação da relação entre o modelo conceitual e as perguntas que o banco de dados deverá responder.
9. Início da organização do dicionário conceitual de dados.

## 6. Considerações finais

A passagem da primeira para a segunda fase representou uma evolução na organização e no desenvolvimento do projeto.

Enquanto a primeira fase teve como principal objetivo investigar a fonte de dados, identificar os problemas existentes e definir o subtema da pesquisa, a segunda fase avançou para a construção da estrutura conceitual do banco de dados.

A principal mudança foi a delimitação dos municípios analisados, agora definidos como Belo Jardim, Caruaru, Petrolina e Recife, além da transformação das informações levantadas anteriormente em um modelo conceitual estruturado.

O DER desenvolvido representa um avanço importante, pois estabelece as entidades, seus atributos e os relacionamentos necessários para organizar as informações sobre contratações públicas, itens, fornecedores, municípios e preços praticados.

Assim, o trabalho da segunda fase mantém a proposta original da primeira, mas apresenta um nível maior de detalhamento e organização, preparando o projeto para as próximas etapas de desenvolvimento do banco de dados.
