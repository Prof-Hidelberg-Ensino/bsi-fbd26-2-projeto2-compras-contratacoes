-- =====================================================================
-- NORMALIZACAO (1FN, 2FN, 3FN) DOS DADOS DE COMPRAS PUBLICAS - PNCP
-- ---------------------------------------------------------------------
-- Origem : public.contratacoes_pncp e public.itens_pncp
--          (restauradas de Dados_compras_publicas.sql)
-- Destino: schema "compras" (as tabelas de origem nao sao alteradas)
-- Banco  : PostgreSQL
--
-- Como executar (depois de restaurar o dump):
--   psql -U postgres -d <banco> -v ON_ERROR_STOP=1 -f normalizacao_3fn.sql
--
-- DECISOES TOMADAS A PARTIR DA ANALISE DOS DADOS
--  1. Linhas repetidas: a origem tem 727.645 contratacoes (669.542 distintas)
--     e 3.905.599 itens (3.700.520 distintos). As repeticoes exatas sao
--     descartadas.
--  2. Chave da contratacao: numero_controle_pncp e unico e equivale a
--     (cnpj_orgao, ano_compra, sequencial_compra). O id_compra NAO e chave:
--     a mesma compra republicada no PNCP recebe varios numeros de controle.
--     PK = id_contratacao (substituta); as duas chaves candidatas naturais
--     ficam como UNIQUE.
--  3. Chave do item: (contratacao, numero_item). O id_compra_item nao e
--     unico e e derivado de id_compra + numero do item.
--  4. Um item pode ter mais de um resultado (fornecedores diferentes), por
--     isso o resultado e uma tabela propria (elimina o grupo repetido - 1FN).
--  5. Atributos do item que dependiam so da contratacao (cnpj_orgao,
--     codigo_unidade, id_compra, numero_controle_pncp) ficam apenas na
--     contratacao (2FN).
--  6. Dependencias transitivas viraram tabelas (3FN): orgao, unidade,
--     municipio, modalidade, modo de disputa, amparo legal, tipo de
--     instrumento, catalogo/PDM, fornecedor e os dominios de texto.
--  7. Quando o mesmo codigo aparece com nomes diferentes (unidade,
--     fornecedor, PDM), vale o nome do registro mais recente.
--  8. Itens cuja contratacao nao existe em contratacoes_pncp (405.345 itens
--     de 40.469 contratacoes) nao sao carregados, pois nao ha cabecalho para
--     referenciar. Eles continuam disponiveis na tabela de origem.
--  9. Colunas sem informacao nao foram levadas: data_encrypted_proposta,
--     data_rendering_proposta e descricao_ncm (100% nulas).
-- 10. Colunas derivadas nao foram armazenadas e voltam na view
--     compras.vw_item_completo: id_compra_item, numero_item_compra
--     (= numero_item_pncp), id_contratacao_pncp (= numero_controle_pncp),
--     margem_preferencia_normal/adicional (= percentual preenchido).
-- =====================================================================

BEGIN;

DROP SCHEMA IF EXISTS compras CASCADE;
CREATE SCHEMA compras;

-- =====================================================================
-- 1. AREA DE PREPARACAO (tabelas temporarias, sem repeticoes)
-- =====================================================================

CREATE TEMP TABLE stg_contratacao AS
SELECT DISTINCT ON (numero_controle_pncp) *
FROM public.contratacoes_pncp
ORDER BY numero_controle_pncp, data_atualizacao DESC;

CREATE TEMP TABLE stg_item AS
SELECT DISTINCT i.*
FROM public.itens_pncp i
WHERE EXISTS (SELECT 1 FROM stg_contratacao c
              WHERE c.numero_controle_pncp = i.numero_controle_pncp);

-- uma versao por item: a mais recente
CREATE TEMP TABLE stg_item_atual AS
SELECT DISTINCT ON (numero_controle_pncp, numero_item_pncp) *
FROM stg_item
ORDER BY numero_controle_pncp, numero_item_pncp,
         data_atualizacao DESC, data_resultado DESC NULLS LAST,
         codigo_item_catalogo, valor_unitario_estimado, descricao_resumida;

-- =====================================================================
-- 2. TABELAS DE DOMINIO
-- =====================================================================

CREATE TABLE compras.esfera (
    codigo_esfera char(1)     PRIMARY KEY,
    nome          varchar(30) NOT NULL UNIQUE
);
INSERT INTO compras.esfera VALUES
    ('F', 'Federal'), ('E', 'Estadual'), ('M', 'Municipal'),
    ('D', 'Distrital'), ('N', 'Não se aplica');

CREATE TABLE compras.poder (
    codigo_poder char(1)     PRIMARY KEY,
    nome         varchar(30) NOT NULL UNIQUE
);
INSERT INTO compras.poder VALUES
    ('E', 'Executivo'), ('L', 'Legislativo'), ('J', 'Judiciário'),
    ('N', 'Não se aplica');

CREATE TABLE compras.municipio (
    codigo_ibge integer      PRIMARY KEY,
    nome        varchar(255) NOT NULL,
    uf          char(2)      NOT NULL
);
INSERT INTO compras.municipio
SELECT DISTINCT ON (codigo_ibge) codigo_ibge::integer, trim(municipio), uf
FROM stg_contratacao
ORDER BY codigo_ibge, data_atualizacao DESC;

-- o codigo sozinho nao determina o nome (3 = Concorrencia eletronica ou presencial),
-- mas o nome determina o codigo
CREATE TABLE compras.modalidade (
    id_modalidade     smallint     PRIMARY KEY,
    codigo_modalidade smallint     NOT NULL,
    nome              varchar(255) NOT NULL UNIQUE
);
INSERT INTO compras.modalidade
SELECT row_number() OVER (ORDER BY codigo_modalidade::smallint, modalidade),
       codigo_modalidade::smallint, modalidade
FROM (SELECT DISTINCT codigo_modalidade, modalidade FROM stg_contratacao) t;

CREATE TABLE compras.modo_disputa (
    codigo_modo_disputa smallint     PRIMARY KEY,
    nome                varchar(255) NOT NULL UNIQUE
);
INSERT INTO compras.modo_disputa
SELECT DISTINCT codigo_modo_disputa::smallint, modo_disputa FROM stg_contratacao;

CREATE TABLE compras.amparo_legal (
    codigo_amparo_legal smallint     PRIMARY KEY,
    nome                varchar(500) NOT NULL UNIQUE,
    descricao           text
);
INSERT INTO compras.amparo_legal
SELECT DISTINCT amparo_legal_codigo::smallint, amparo_legal_nome, amparo_legal_descricao
FROM stg_contratacao;

CREATE TABLE compras.tipo_instrumento (
    codigo_tipo_instrumento smallint     PRIMARY KEY,
    nome                    varchar(255) NOT NULL UNIQUE
);
INSERT INTO compras.tipo_instrumento
SELECT DISTINCT tipo_instrumento_codigo::smallint, tipo_instrumento_nome FROM stg_contratacao;

CREATE TABLE compras.orcamento_sigiloso (
    codigo_orcamento_sigiloso smallint     PRIMARY KEY,
    descricao                 varchar(255) NOT NULL UNIQUE
);
INSERT INTO compras.orcamento_sigiloso
SELECT DISTINCT orcamento_sigiloso_codigo::smallint, orcamento_sigiloso_descricao
FROM stg_contratacao;

CREATE TABLE compras.situacao_contratacao (
    id_situacao_contratacao smallint     PRIMARY KEY,
    nome                    varchar(255) NOT NULL UNIQUE
);
INSERT INTO compras.situacao_contratacao
SELECT row_number() OVER (ORDER BY situacao), situacao
FROM (SELECT DISTINCT situacao FROM stg_contratacao) t;

CREATE TABLE compras.tipo_item (
    codigo_tipo_item char(1)     PRIMARY KEY,
    nome             varchar(30) NOT NULL UNIQUE
);
INSERT INTO compras.tipo_item
SELECT DISTINCT material_ou_servico, material_ou_servico_nome FROM stg_item;

CREATE TABLE compras.categoria_item (
    id_categoria_item smallint     PRIMARY KEY,
    nome              varchar(255) NOT NULL UNIQUE
);
INSERT INTO compras.categoria_item
SELECT row_number() OVER (ORDER BY categoria_item), categoria_item
FROM (SELECT DISTINCT categoria_item FROM stg_item) t;

CREATE TABLE compras.criterio_julgamento (
    id_criterio_julgamento smallint     PRIMARY KEY,
    nome                   varchar(255) NOT NULL UNIQUE
);
INSERT INTO compras.criterio_julgamento
SELECT row_number() OVER (ORDER BY criterio_julgamento), criterio_julgamento
FROM (SELECT DISTINCT criterio_julgamento FROM stg_item) t;

CREATE TABLE compras.situacao_item (
    id_situacao_item smallint     PRIMARY KEY,
    nome             varchar(255) NOT NULL UNIQUE
);
INSERT INTO compras.situacao_item
SELECT row_number() OVER (ORDER BY situacao_item), situacao_item
FROM (SELECT DISTINCT situacao_item FROM stg_item) t;

CREATE TABLE compras.tipo_beneficio (
    id_tipo_beneficio smallint     PRIMARY KEY,
    nome              varchar(255) NOT NULL UNIQUE
);
INSERT INTO compras.tipo_beneficio
SELECT row_number() OVER (ORDER BY tipo_beneficio), tipo_beneficio
FROM (SELECT DISTINCT tipo_beneficio FROM stg_item) t;

-- texto livre na origem (4.693 grafias). Padronizado em maiusculas e sem espacos sobrando
CREATE TABLE compras.unidade_medida (
    id_unidade_medida integer      PRIMARY KEY,
    descricao         varchar(100) NOT NULL UNIQUE
);
INSERT INTO compras.unidade_medida
SELECT row_number() OVER (ORDER BY descricao), descricao
FROM (SELECT DISTINCT trim(regexp_replace(upper(unidade_medida), '\s+', ' ', 'g')) AS descricao
      FROM stg_item) t
WHERE descricao <> '';

-- =====================================================================
-- 3. ORGAO E UNIDADE COMPRADORA
-- =====================================================================

-- cnpj -> razao social, esfera, poder (sem excecoes nos dados)
CREATE TABLE compras.orgao (
    cnpj_orgao    char(14)     PRIMARY KEY,
    razao_social  varchar(500) NOT NULL,
    codigo_esfera char(1)      NOT NULL REFERENCES compras.esfera,
    codigo_poder  char(1)      NOT NULL REFERENCES compras.poder
);
INSERT INTO compras.orgao
SELECT DISTINCT ON (cnpj_orgao) cnpj_orgao, trim(razao_social_orgao), esfera, poder
FROM stg_contratacao
ORDER BY cnpj_orgao, data_atualizacao DESC;

-- o codigo da unidade se repete entre orgaos, entao a chave e (orgao, unidade)
CREATE TABLE compras.unidade (
    cnpj_orgao     char(14)     NOT NULL REFERENCES compras.orgao,
    codigo_unidade varchar(20)  NOT NULL,
    nome           varchar(500) NOT NULL,
    codigo_ibge    integer      NOT NULL REFERENCES compras.municipio,
    PRIMARY KEY (cnpj_orgao, codigo_unidade)
);
INSERT INTO compras.unidade
SELECT DISTINCT ON (cnpj_orgao, codigo_unidade)
       cnpj_orgao, codigo_unidade, trim(nome_unidade), codigo_ibge::integer
FROM stg_contratacao
ORDER BY cnpj_orgao, codigo_unidade, data_atualizacao DESC;

-- =====================================================================
-- 4. CONTRATACAO
-- =====================================================================

CREATE TABLE compras.contratacao (
    id_contratacao            integer       PRIMARY KEY,
    numero_controle_pncp      varchar(40)   NOT NULL UNIQUE,
    cnpj_orgao                char(14)      NOT NULL,
    ano_compra                smallint      NOT NULL,
    sequencial_compra         integer       NOT NULL,
    codigo_unidade            varchar(20)   NOT NULL,
    id_compra                 varchar(30)   NOT NULL,
    numero_compra             varchar(20)   NOT NULL,
    processo                  varchar(255),
    objeto_compra             text,
    informacao_complementar   text,
    id_modalidade             smallint      NOT NULL REFERENCES compras.modalidade,
    codigo_modo_disputa       smallint      NOT NULL REFERENCES compras.modo_disputa,
    codigo_amparo_legal       smallint      NOT NULL REFERENCES compras.amparo_legal,
    codigo_tipo_instrumento   smallint      NOT NULL REFERENCES compras.tipo_instrumento,
    codigo_orcamento_sigiloso smallint      NOT NULL REFERENCES compras.orcamento_sigiloso,
    id_situacao_contratacao   smallint      NOT NULL REFERENCES compras.situacao_contratacao,
    srp                       boolean       NOT NULL,
    existe_resultado          boolean       NOT NULL,
    contratacao_excluida      boolean       NOT NULL,
    valor_total_estimado      numeric(20,2),
    valor_total_homologado    numeric(20,2),
    data_publicacao           timestamp     NOT NULL,
    data_inclusao             timestamp     NOT NULL,
    data_atualizacao          timestamp     NOT NULL,
    data_abertura_proposta    timestamp,
    UNIQUE (cnpj_orgao, ano_compra, sequencial_compra),
    FOREIGN KEY (cnpj_orgao, codigo_unidade) REFERENCES compras.unidade
);
INSERT INTO compras.contratacao
SELECT row_number() OVER (ORDER BY c.numero_controle_pncp),
       c.numero_controle_pncp,
       c.cnpj_orgao,
       c.ano_compra_pncp::smallint,
       c.sequencial_compra_pncp::integer,
       c.codigo_unidade,
       c.id_compra,
       c.numero_compra,
       nullif(trim(c.processo), ''),
       nullif(trim(c.objeto_compra), ''),
       nullif(trim(c.informacao_complementar), ''),
       m.id_modalidade,
       c.codigo_modo_disputa::smallint,
       c.amparo_legal_codigo::smallint,
       c.tipo_instrumento_codigo::smallint,
       c.orcamento_sigiloso_codigo::smallint,
       s.id_situacao_contratacao,
       c.srp = 'True',
       c.existe_resultado = 'True',
       c.contratacao_excluida = 'True',
       c.valor_total_estimado::numeric(20,2),
       c.valor_total_homologado::numeric(20,2),
       c.data_publicacao::timestamp,
       c.data_inclusao::timestamp,
       c.data_atualizacao::timestamp,
       c.data_abertura_proposta::timestamp
FROM stg_contratacao c
JOIN compras.modalidade m           ON m.nome = c.modalidade
JOIN compras.situacao_contratacao s ON s.nome = c.situacao;

-- =====================================================================
-- 5. CATALOGO (PDM -> classe, item de catalogo -> PDM / grupo de servico)
-- =====================================================================

CREATE TABLE compras.pdm (
    codigo_pdm    integer      PRIMARY KEY,
    nome          varchar(500) NOT NULL,
    codigo_classe integer      NOT NULL
);
INSERT INTO compras.pdm
SELECT DISTINCT ON (codigo_pdm) codigo_pdm::integer, trim(nome_pdm), codigo_classe::integer
FROM stg_item
WHERE codigo_pdm IS NOT NULL
ORDER BY codigo_pdm, data_atualizacao DESC, nome_pdm;

-- o mesmo codigo existe para material e para servico, entao o tipo faz parte da chave.
-- Material aponta para o PDM, servico aponta para o grupo de servico
CREATE TABLE compras.item_catalogo (
    codigo_tipo_item     char(1) NOT NULL REFERENCES compras.tipo_item,
    codigo_item_catalogo integer NOT NULL,
    codigo_pdm           integer REFERENCES compras.pdm,
    codigo_grupo_servico integer,
    PRIMARY KEY (codigo_tipo_item, codigo_item_catalogo)
);
INSERT INTO compras.item_catalogo
SELECT DISTINCT ON (material_ou_servico, codigo_item_catalogo)
       material_ou_servico, codigo_item_catalogo::integer,
       codigo_pdm::integer, codigo_grupo::integer
FROM stg_item
WHERE codigo_item_catalogo IS NOT NULL
ORDER BY material_ou_servico, codigo_item_catalogo, data_atualizacao DESC, codigo_grupo;

-- =====================================================================
-- 6. FORNECEDOR
-- =====================================================================

-- codigo_fornecedor mistura CNPJ, CPF e identificadores estrangeiros, por isso e texto
CREATE TABLE compras.fornecedor (
    id_fornecedor     integer      PRIMARY KEY,
    codigo_fornecedor varchar(60)  NOT NULL UNIQUE,
    nome              varchar(500) NOT NULL
);
INSERT INTO compras.fornecedor
SELECT row_number() OVER (ORDER BY codigo_fornecedor), codigo_fornecedor, nome
FROM (SELECT DISTINCT ON (codigo_fornecedor) codigo_fornecedor, trim(nome_fornecedor) AS nome
      FROM stg_item
      WHERE codigo_fornecedor IS NOT NULL
      ORDER BY codigo_fornecedor, data_atualizacao DESC, nome_fornecedor) t;

-- =====================================================================
-- 7. ITEM DA CONTRATACAO
-- =====================================================================

CREATE TABLE compras.item_contratacao (
    id_contratacao           integer       NOT NULL REFERENCES compras.contratacao,
    numero_item              integer       NOT NULL,
    numero_grupo             integer,
    descricao_resumida       text,
    descricao_detalhada      text,
    codigo_tipo_item         char(1)       NOT NULL REFERENCES compras.tipo_item,
    codigo_item_catalogo     integer,
    id_unidade_medida        integer       REFERENCES compras.unidade_medida,
    id_categoria_item        smallint      NOT NULL REFERENCES compras.categoria_item,
    id_criterio_julgamento   smallint      NOT NULL REFERENCES compras.criterio_julgamento,
    id_situacao_item         smallint      NOT NULL REFERENCES compras.situacao_item,
    id_tipo_beneficio        smallint      NOT NULL REFERENCES compras.tipo_beneficio,
    orcamento_sigiloso       boolean       NOT NULL,
    incentivo_produtivo_basico boolean     NOT NULL,
    tem_resultado            boolean       NOT NULL,
    quantidade               numeric(20,4),
    valor_unitario_estimado  numeric(20,4),
    valor_total_estimado     numeric(20,4),
    percentual_margem_preferencia_normal    numeric(7,4),
    percentual_margem_preferencia_adicional numeric(7,4),
    codigo_ncm               varchar(10),
    data_inclusao            timestamp     NOT NULL,
    data_atualizacao         timestamp     NOT NULL,
    PRIMARY KEY (id_contratacao, numero_item),
    FOREIGN KEY (codigo_tipo_item, codigo_item_catalogo) REFERENCES compras.item_catalogo
);
INSERT INTO compras.item_contratacao
SELECT c.id_contratacao,
       i.numero_item_pncp::integer,
       i.numero_grupo::integer,
       nullif(trim(i.descricao_resumida), ''),
       nullif(trim(i.descricao_detalhada), ''),
       i.material_ou_servico,
       i.codigo_item_catalogo::integer,
       um.id_unidade_medida,
       ca.id_categoria_item,
       cj.id_criterio_julgamento,
       si.id_situacao_item,
       tb.id_tipo_beneficio,
       i.orcamento_sigiloso = 'True',
       i.incentivo_produtivo_basico = 'True',
       coalesce(i.tem_resultado = 'True', false),
       i.quantidade::numeric(20,4),
       i.valor_unitario_estimado::numeric(20,4),
       i.valor_total::numeric(20,4),
       i.percentual_margem_preferencia_normal::numeric(7,4),
       i.percentual_margem_preferencia_adicional::numeric(7,4),
       i.codigo_ncm,
       i.data_inclusao::timestamp,
       i.data_atualizacao::timestamp
FROM stg_item_atual i
JOIN compras.contratacao c          ON c.numero_controle_pncp = i.numero_controle_pncp
JOIN compras.categoria_item ca      ON ca.nome = i.categoria_item
JOIN compras.criterio_julgamento cj ON cj.nome = i.criterio_julgamento
JOIN compras.situacao_item si       ON si.nome = i.situacao_item
JOIN compras.tipo_beneficio tb      ON tb.nome = i.tipo_beneficio
LEFT JOIN compras.unidade_medida um
       ON um.descricao = trim(regexp_replace(upper(i.unidade_medida), '\s+', ' ', 'g'));

-- =====================================================================
-- 8. RESULTADO DO ITEM (um item pode ter mais de um fornecedor vencedor)
-- =====================================================================

CREATE TABLE compras.resultado_item (
    id_contratacao       integer  NOT NULL,
    numero_item          integer  NOT NULL,
    sequencial_resultado smallint NOT NULL,
    id_fornecedor        integer  NOT NULL REFERENCES compras.fornecedor,
    data_resultado       date,
    quantidade           numeric(20,4),
    valor_unitario       numeric(20,4),
    valor_total          numeric(20,4),
    PRIMARY KEY (id_contratacao, numero_item, sequencial_resultado),
    FOREIGN KEY (id_contratacao, numero_item) REFERENCES compras.item_contratacao
);
INSERT INTO compras.resultado_item
SELECT c.id_contratacao,
       r.numero_item,
       row_number() OVER (PARTITION BY c.id_contratacao, r.numero_item
                          ORDER BY r.data_resultado, f.id_fornecedor,
                                   r.valor_unitario, r.quantidade, r.valor_total),
       f.id_fornecedor,
       r.data_resultado,
       r.quantidade,
       r.valor_unitario,
       r.valor_total
FROM (SELECT DISTINCT numero_controle_pncp,
             numero_item_pncp::integer              AS numero_item,
             codigo_fornecedor,
             data_resultado::timestamp::date        AS data_resultado,
             quantidade_resultado::numeric(20,4)     AS quantidade,
             valor_unitario_resultado::numeric(20,4) AS valor_unitario,
             valor_total_resultado::numeric(20,4)    AS valor_total
      FROM stg_item
      WHERE codigo_fornecedor IS NOT NULL) r
JOIN compras.contratacao c ON c.numero_controle_pncp = r.numero_controle_pncp
JOIN compras.fornecedor f  ON f.codigo_fornecedor = r.codigo_fornecedor;

-- =====================================================================
-- 9. INDICES DE APOIO
-- =====================================================================

CREATE INDEX ix_contratacao_unidade     ON compras.contratacao (cnpj_orgao, codigo_unidade);
CREATE INDEX ix_contratacao_publicacao  ON compras.contratacao (data_publicacao);
CREATE INDEX ix_contratacao_id_compra   ON compras.contratacao (id_compra);
CREATE INDEX ix_item_catalogo           ON compras.item_contratacao (codigo_tipo_item, codigo_item_catalogo);
CREATE INDEX ix_resultado_fornecedor    ON compras.resultado_item (id_fornecedor);
CREATE INDEX ix_resultado_data          ON compras.resultado_item (data_resultado);

-- =====================================================================
-- 10. VIEW DE CONSULTA (devolve a visao "larga" sem armazenar redundancia)
-- =====================================================================

CREATE VIEW compras.vw_item_completo AS
SELECT c.id_contratacao,
       c.numero_controle_pncp,
       c.numero_controle_pncp                              AS id_contratacao_pncp,
       c.id_compra,
       c.id_compra || lpad(i.numero_item::text, 5, '0')    AS id_compra_item,
       c.ano_compra,
       c.data_publicacao,
       mo.nome                                             AS modalidade,
       sc.nome                                             AS situacao_contratacao,
       c.valor_total_estimado                              AS valor_total_estimado_contratacao,
       c.valor_total_homologado                            AS valor_total_homologado_contratacao,
       o.cnpj_orgao,
       o.razao_social                                      AS razao_social_orgao,
       e.nome                                              AS esfera,
       p.nome                                              AS poder,
       u.codigo_unidade,
       u.nome                                              AS nome_unidade,
       mu.codigo_ibge,
       mu.nome                                             AS municipio,
       mu.uf,
       i.numero_item,
       i.numero_item                                       AS numero_item_compra,
       i.descricao_resumida,
       i.descricao_detalhada,
       ti.nome                                             AS material_ou_servico,
       i.codigo_item_catalogo,
       pd.codigo_classe,
       ic.codigo_grupo_servico,
       ic.codigo_pdm,
       pd.nome                                             AS nome_pdm,
       um.descricao                                        AS unidade_medida,
       cj.nome                                             AS criterio_julgamento,
       si.nome                                             AS situacao_item,
       tb.nome                                             AS tipo_beneficio,
       i.quantidade,
       i.valor_unitario_estimado,
       i.valor_total_estimado,
       i.percentual_margem_preferencia_normal IS NOT NULL    AS margem_preferencia_normal,
       i.percentual_margem_preferencia_normal,
       i.percentual_margem_preferencia_adicional IS NOT NULL AS margem_preferencia_adicional,
       i.percentual_margem_preferencia_adicional,
       r.sequencial_resultado,
       r.data_resultado,
       f.codigo_fornecedor,
       f.nome                                              AS nome_fornecedor,
       r.quantidade                                        AS quantidade_resultado,
       r.valor_unitario                                    AS valor_unitario_resultado,
       r.valor_total                                       AS valor_total_resultado
FROM compras.item_contratacao i
JOIN compras.contratacao c           ON c.id_contratacao = i.id_contratacao
JOIN compras.modalidade mo           ON mo.id_modalidade = c.id_modalidade
JOIN compras.situacao_contratacao sc ON sc.id_situacao_contratacao = c.id_situacao_contratacao
JOIN compras.unidade u               ON u.cnpj_orgao = c.cnpj_orgao AND u.codigo_unidade = c.codigo_unidade
JOIN compras.orgao o                 ON o.cnpj_orgao = u.cnpj_orgao
JOIN compras.esfera e                ON e.codigo_esfera = o.codigo_esfera
JOIN compras.poder p                 ON p.codigo_poder = o.codigo_poder
JOIN compras.municipio mu            ON mu.codigo_ibge = u.codigo_ibge
JOIN compras.tipo_item ti            ON ti.codigo_tipo_item = i.codigo_tipo_item
JOIN compras.criterio_julgamento cj  ON cj.id_criterio_julgamento = i.id_criterio_julgamento
JOIN compras.situacao_item si        ON si.id_situacao_item = i.id_situacao_item
JOIN compras.tipo_beneficio tb       ON tb.id_tipo_beneficio = i.id_tipo_beneficio
LEFT JOIN compras.unidade_medida um  ON um.id_unidade_medida = i.id_unidade_medida
LEFT JOIN compras.item_catalogo ic   ON ic.codigo_tipo_item = i.codigo_tipo_item
                                    AND ic.codigo_item_catalogo = i.codigo_item_catalogo
LEFT JOIN compras.pdm pd             ON pd.codigo_pdm = ic.codigo_pdm
LEFT JOIN compras.resultado_item r   ON r.id_contratacao = i.id_contratacao AND r.numero_item = i.numero_item
LEFT JOIN compras.fornecedor f       ON f.id_fornecedor = r.id_fornecedor;

DROP TABLE stg_item_atual;
DROP TABLE stg_item;
DROP TABLE stg_contratacao;

COMMIT;

-- =====================================================================
-- 11. CONFERENCIA (contagem por tabela)
-- =====================================================================

SELECT 'esfera' AS tabela, count(*) AS linhas FROM compras.esfera
UNION ALL SELECT 'poder', count(*) FROM compras.poder
UNION ALL SELECT 'municipio', count(*) FROM compras.municipio
UNION ALL SELECT 'orgao', count(*) FROM compras.orgao
UNION ALL SELECT 'unidade', count(*) FROM compras.unidade
UNION ALL SELECT 'modalidade', count(*) FROM compras.modalidade
UNION ALL SELECT 'modo_disputa', count(*) FROM compras.modo_disputa
UNION ALL SELECT 'amparo_legal', count(*) FROM compras.amparo_legal
UNION ALL SELECT 'tipo_instrumento', count(*) FROM compras.tipo_instrumento
UNION ALL SELECT 'orcamento_sigiloso', count(*) FROM compras.orcamento_sigiloso
UNION ALL SELECT 'situacao_contratacao', count(*) FROM compras.situacao_contratacao
UNION ALL SELECT 'contratacao', count(*) FROM compras.contratacao
UNION ALL SELECT 'tipo_item', count(*) FROM compras.tipo_item
UNION ALL SELECT 'pdm', count(*) FROM compras.pdm
UNION ALL SELECT 'item_catalogo', count(*) FROM compras.item_catalogo
UNION ALL SELECT 'unidade_medida', count(*) FROM compras.unidade_medida
UNION ALL SELECT 'categoria_item', count(*) FROM compras.categoria_item
UNION ALL SELECT 'criterio_julgamento', count(*) FROM compras.criterio_julgamento
UNION ALL SELECT 'situacao_item', count(*) FROM compras.situacao_item
UNION ALL SELECT 'tipo_beneficio', count(*) FROM compras.tipo_beneficio
UNION ALL SELECT 'fornecedor', count(*) FROM compras.fornecedor
UNION ALL SELECT 'item_contratacao', count(*) FROM compras.item_contratacao
UNION ALL SELECT 'resultado_item', count(*) FROM compras.resultado_item;
