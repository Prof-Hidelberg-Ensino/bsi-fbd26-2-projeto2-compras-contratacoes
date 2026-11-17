# Schema PNCP – Contratações e Itens

Script de criação das tabelas utilizadas para armazenar dados do PNCP (Portal Nacional de Contratações Públicas).

## Tabelas

| Tabela | Descrição |
|---|---|
| `public.contratacoes_pncp` | Dados gerais de cada contratação (órgão, modalidade, valores, datas, situação). |
| `public.itens_pncp` | Itens de cada contratação (descrição, quantidade, valores, fornecedor, resultado). |

**Relacionamento provável:** as duas tabelas compartilham `id_compra` (e também `numero_controle_pncp`), que pode ser usado para ligar os itens à sua contratação.

## Script SQL

```sql
CREATE TABLE public.contratacoes_pncp (
    id_compra character varying(100),
    numero_controle_pncp character varying(100),
    ano_compra_pncp character varying(10),
    sequencial_compra_pncp character varying(50),
    cnpj_orgao character varying(50),
    razao_social_orgao character varying(500),
    esfera character varying(50),
    poder character varying(50),
    codigo_unidade character varying(100),
    nome_unidade character varying(500),
    uf character varying(10),
    municipio character varying(255),
    codigo_ibge character varying(50),
    numero_compra character varying(100),
    codigo_modalidade character varying(50),
    modalidade character varying(255),
    srp character varying(50),
    codigo_modo_disputa character varying(50),
    modo_disputa character varying(255),
    amparo_legal_codigo character varying(50),
    amparo_legal_nome character varying(500),
    amparo_legal_descricao text,
    informacao_complementar text,
    processo character varying(255),
    objeto_compra text,
    existe_resultado character varying(50),
    orcamento_sigiloso_codigo character varying(50),
    orcamento_sigiloso_descricao character varying(255),
    situacao character varying(255),
    tipo_instrumento_codigo character varying(50),
    tipo_instrumento_nome character varying(255),
    valor_total_estimado numeric(20,2),
    valor_total_homologado numeric(20,2),
    data_inclusao character varying(100),
    data_atualizacao character varying(100),
    data_publicacao character varying(100),
    data_abertura_proposta character varying(100),
    data_encrypted_proposta character varying(255),
    data_rendering_proposta character varying(100),
    contratacao_excluida character varying(50)
);


--
-- TOC entry 219 (class 1259 OID 20200)
-- Name: itens_pncp; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.itens_pncp (
    id_compra text,
    id_compra_item text,
    id_contratacao_pncp text,
    codigo_unidade text,
    cnpj_orgao text,
    numero_item_pncp integer,
    numero_item_compra integer,
    numero_grupo integer,
    descricao_resumida text,
    material_ou_servico text,
    material_ou_servico_nome text,
    codigo_classe text,
    codigo_grupo text,
    codigo_item_catalogo text,
    descricao_detalhada text,
    unidade_medida text,
    orcamento_sigiloso text,
    categoria_item text,
    criterio_julgamento text,
    situacao_item text,
    tipo_beneficio text,
    incentivo_produtivo_basico text,
    quantidade numeric,
    valor_unitario_estimado numeric,
    valor_total numeric,
    tem_resultado text,
    codigo_fornecedor text,
    nome_fornecedor text,
    quantidade_resultado numeric,
    valor_unitario_resultado numeric,
    valor_total_resultado numeric,
    data_inclusao timestamp without time zone,
    data_atualizacao timestamp without time zone,
    data_resultado timestamp without time zone,
    margem_preferencia_normal text,
    percentual_margem_preferencia_normal numeric,
    margem_preferencia_adicional text,
    percentual_margem_preferencia_adicional numeric,
    codigo_ncm text,
    descricao_ncm text,
    numero_controle_pncp text,
    codigo_pdm text,
    nome_pdm text
);
```

## Observações

- Nenhuma das tabelas define chave primária, índices ou chaves estrangeiras.
- Em `contratacoes_pncp`, as colunas de data (`data_inclusao`, `data_atualizacao`, `data_publicacao`, etc.) estão como `character varying`; em `itens_pncp` são `timestamp without time zone`.
- Valores monetários: `numeric(20,2)` em `contratacoes_pncp` e `numeric` sem precisão fixa em `itens_pncp`.
