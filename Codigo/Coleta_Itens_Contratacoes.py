import requests
import csv
import time

# ==========================================
# CONFIGURAÇÕES
# ==========================================

URL = "https://dadosabertos.compras.gov.br/modulo-contratacoes/2_consultarItensContratacoes_PNCP_14133"

DATA_INICIAL = "2024-01-01"
DATA_FINAL = "2024-12-31"

TAMANHO_PAGINA = 500

ARQUIVO_CSV = "/home/jeferson/Downloads/itens_contratacoes_2024.csv"


# ==========================================
# CAMPOS DO CSV
# ==========================================

colunas = [
    "id_compra",
    "id_compra_item",
    "id_contratacao_pncp",
    "codigo_unidade",
    "cnpj_orgao",

    "numero_item_pncp",
    "numero_item_compra",
    "numero_grupo",

    "descricao_resumida",
    "material_ou_servico",
    "material_ou_servico_nome",

    "codigo_classe",
    "codigo_grupo",
    "codigo_item_catalogo",

    "descricao_detalhada",
    "unidade_medida",

    "orcamento_sigiloso",

    "categoria_item",
    "criterio_julgamento",

    "situacao_item",
    "tipo_beneficio",

    "incentivo_produtivo_basico",

    "quantidade",
    "valor_unitario_estimado",
    "valor_total",

    "tem_resultado",
    "codigo_fornecedor",
    "nome_fornecedor",

    "quantidade_resultado",
    "valor_unitario_resultado",
    "valor_total_resultado",

    "data_inclusao",
    "data_atualizacao",
    "data_resultado",

    "margem_preferencia_normal",
    "percentual_margem_preferencia_normal",

    "margem_preferencia_adicional",
    "percentual_margem_preferencia_adicional",

    "codigo_ncm",
    "descricao_ncm",

    "numero_controle_pncp",

    "codigo_pdm",
    "nome_pdm"
]


# ==========================================
# ABRE O CSV
# ==========================================

with open(
    ARQUIVO_CSV,
    "w",
    newline="",
    encoding="utf-8-sig"
) as arquivo_csv:

    escritor = csv.DictWriter(
        arquivo_csv,
        fieldnames=colunas
    )

    escritor.writeheader()

    pagina = 1
    total_geral = 0
    total_registros = None
    total_paginas = None

    # ==========================================
    # PERCORRE TODAS AS PÁGINAS
    # ==========================================

    while True:

        print()
        print("------------------------------------------")
        print(f"Baixando página {pagina}...")
        print("------------------------------------------")

        parametros = {
            "pagina": pagina,
            "tamanhoPagina": TAMANHO_PAGINA,
            "dataInclusaoPncpInicial": DATA_INICIAL,
            "dataInclusaoPncpFinal": DATA_FINAL
        }

        # ==========================================
        # CONSULTA API
        # ==========================================

        try:

            resposta = requests.get(
                URL,
                params=parametros,
                timeout=120
            )

            resposta.raise_for_status()

            dados = resposta.json()

        except Exception as erro:

            print()
            print("ERRO AO CONSULTAR A API:")
            print(erro)
            print()
            print("Tentando novamente em 5 segundos...")

            time.sleep(5)

            continue

        # ==========================================
        # PEGA OS REGISTROS
        # ==========================================

        registros = dados.get(
            "resultado",
            []
        )

        # ==========================================
        # PEGA TOTAL DE REGISTROS E PÁGINAS
        # ==========================================

        if total_registros is None:

            total_registros = dados.get(
                "totalRegistros",
                0
            )

            total_paginas = dados.get(
                "totalPaginas",
                0
            )

            print()
            print(f"Total de registros: {total_registros}")
            print(f"Total de páginas: {total_paginas}")
            print()

        # ==========================================
        # SALVA OS ITENS
        # ==========================================

        for item in registros:

            escritor.writerow({

                "id_compra":
                    item.get("idCompra"),

                "id_compra_item":
                    item.get("idCompraItem"),

                "id_contratacao_pncp":
                    item.get("idContratacaoPNCP"),

                "codigo_unidade":
                    item.get("unidadeOrgaoCodigoUnidade"),

                "cnpj_orgao":
                    item.get("orgaoEntidadeCnpj"),

                "numero_item_pncp":
                    item.get("numeroItemPncp"),

                "numero_item_compra":
                    item.get("numeroItemCompra"),

                "numero_grupo":
                    item.get("numeroGrupo"),

                "descricao_resumida":
                    item.get("descricaoResumida"),

                "material_ou_servico":
                    item.get("materialOuServico"),

                "material_ou_servico_nome":
                    item.get("materialOuServicoNome"),

                "codigo_classe":
                    item.get("codigoClasse"),

                "codigo_grupo":
                    item.get("codigoGrupo"),

                "codigo_item_catalogo":
                    item.get("codItemCatalogo"),

                "descricao_detalhada":
                    item.get("descricaodetalhada"),

                "unidade_medida":
                    item.get("unidadeMedida"),

                "orcamento_sigiloso":
                    item.get("orcamentoSigiloso"),

                "categoria_item":
                    item.get("itemCategoriaNome"),

                "criterio_julgamento":
                    item.get("criterioJulgamentoNome"),

                "situacao_item":
                    item.get("situacaoCompraItemNome"),

                "tipo_beneficio":
                    item.get("tipoBeneficioNome"),

                "incentivo_produtivo_basico":
                    item.get("incentivoProdutivoBasico"),

                "quantidade":
                    item.get("quantidade"),

                "valor_unitario_estimado":
                    item.get("valorUnitarioEstimado"),

                "valor_total":
                    item.get("valorTotal"),

                "tem_resultado":
                    item.get("temResultado"),

                "codigo_fornecedor":
                    item.get("codFornecedor"),

                "nome_fornecedor":
                    item.get("nomeFornecedor"),

                "quantidade_resultado":
                    item.get("quantidadeResultado"),

                "valor_unitario_resultado":
                    item.get("valorUnitarioResultado"),

                "valor_total_resultado":
                    item.get("valorTotalResultado"),

                "data_inclusao":
                    item.get("dataInclusaoPncp"),

                "data_atualizacao":
                    item.get("dataAtualizacaoPncp"),

                "data_resultado":
                    item.get("dataResultado"),

                "margem_preferencia_normal":
                    item.get("margemPreferenciaNormal"),

                "percentual_margem_preferencia_normal":
                    item.get("percentualMargemPreferenciaNormal"),

                "margem_preferencia_adicional":
                    item.get("margemPreferenciaAdicional"),

                "percentual_margem_preferencia_adicional":
                    item.get("percentualMargemPreferenciaAdicional"),

                "codigo_ncm":
                    item.get("codigoNCM"),

                "descricao_ncm":
                    item.get("descricaoNCM"),

                "numero_controle_pncp":
                    item.get("numeroControlePNCPCompra"),

                "codigo_pdm":
                    item.get("codigoPdm"),

                "nome_pdm":
                    item.get("nomePdm")
            })

            total_geral += 1

        # ==========================================
        # MOSTRA PROGRESSO
        # ==========================================

        print(
            f"Página {pagina} concluída | "
            f"{total_geral}/{total_registros} registros"
        )

        # ==========================================
        # VERIFICA SE TERMINOU
        # ==========================================

        if not registros:
            break

        if pagina >= total_paginas:
            break

        pagina += 1

        # Pequena pausa para não sobrecarregar a API
        time.sleep(0.2)


# ==========================================
# FINAL
# ==========================================

print()
print("==========================================")
print("DOWNLOAD CONCLUÍDO!")
print("==========================================")
print(f"Total baixado: {total_geral}")
print(f"Arquivo: {ARQUIVO_CSV}")
print("==========================================")