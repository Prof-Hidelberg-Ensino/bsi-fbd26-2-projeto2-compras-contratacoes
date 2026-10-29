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
CREATE TABLE public.orgao (
  codigo_unidade text PRIMARY KEY,
  cnpj_orgao     text,
  razao_social   text,
  nome_unidade   text,
  codigo_ibge    text REFERENCES public.municipio(codigo_ibge)
);

-- 3. FORNECEDOR
CREATE TABLE public.fornecedor (
  codigo_fornecedor text PRIMARY KEY,
  nome_fornecedor   text
);

-- 4. CONTRATAÇÃO (realizada por um órgão)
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
  codigo_unidade         text REFERENCES public.orgao(codigo_unidade)
);

-- 5. ITEM DA CONTRATAÇÃO (pertence a uma contratação)
--    codigo_item_catalogo identifica o mesmo produto/serviço entre compras
CREATE TABLE public.item_contratacao (
  id_compra_item          text PRIMARY KEY,
  id_compra               text REFERENCES public.contratacao(id_compra),
  numero_item_pncp        int,
  descricao_resumida      text,
  codigo_item_catalogo    text,
  material_ou_servico     text,
  unidade_medida          text,
  quantidade              numeric(18,4),
  valor_unitario_estimado numeric(18,4)
);

-- 6. RESULTADO DO ITEM (relação N para N entre item e fornecedor)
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
