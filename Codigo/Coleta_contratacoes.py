import requests
import csv
import time

# ==========================================
# CONFIGURAÇÕES
# ==========================================

URL = "https://dadosabertos.compras.gov.br/modulo-contratacoes/1_consultarContratacoes_PNCP_14133"

DATA_INICIAL = "2024-01-01"
DATA_FINAL = "2024-12-31"

# Modalidades que possuem registros
MODALIDADES = [3, 5, 6, 7]

TAMANHO_PAGINA = 500

ARQUIVO_CSV = "/home/jeferson/Downloads/contratacoes_2024.csv"


# ==========================================
# CAMPOS DO CSV
# ==========================================

colunas = [
    "id_compra",
    "numero_controle_pncp",
    "ano_compra_pncp",
    "sequencial_compra_pncp",
    "cnpj_orgao",
    "razao_social_orgao",
    "esfera",
    "poder",
    "codigo_unidade",
    "nome_unidade",
    "uf",
    "municipio",
    "codigo_ibge",
    "numero_compra",
    "codigo_modalidade",
    "modalidade",
    "srp",
    "codigo_modo_disputa",
    "modo_disputa",
    "amparo_legal_codigo",
    "amparo_legal_nome",
    "amparo_legal_descricao",
    "informacao_complementar",
    "processo",
    "objeto_compra",
    "existe_resultado",
    "orcamento_sigiloso_codigo",
    "orcamento_sigiloso_descricao",
    "situacao",
    "tipo_instrumento_codigo",
    "tipo_instrumento_nome",
    "valor_total_estimado",
    "valor_total_homologado",
    "data_inclusao",
    "data_atualizacao",
    "data_publicacao",
    "data_abertura_proposta",
    "data_encerramento_proposta",
    "contratacao_excluida"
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

    total_geral = 0


    # ==========================================
    # PERCORRE AS MODALIDADES
    # ==========================================

    for codigo_modalidade in MODALIDADES:

        print()
        print("====================================")
        print(f"MODALIDADE {codigo_modalidade}")
        print("====================================")

        pagina = 1
        total_registros = None
        total_baixados = 0


        # ==========================================
        # PERCORRE AS PÁGINAS
        # ==========================================

        while True:

            print(
                f"Baixando modalidade {codigo_modalidade} "
                f"- página {pagina}..."
            )

            parametros = {
                "pagina": pagina,
                "tamanhoPagina": TAMANHO_PAGINA,
                "dataPublicacaoPncpInicial": DATA_INICIAL,
                "dataPublicacaoPncpFinal": DATA_FINAL,
                "codigoModalidade": codigo_modalidade
            }


            # ==========================================
            # CONSULTA API
            # ==========================================

            try:

                resposta = requests.get(
                    URL,
                    params=parametros,
                    timeout=60
                )

                resposta.raise_for_status()

                dados = resposta.json()

            except Exception as erro:

                print()
                print("ERRO AO CONSULTAR A API:")
                print(erro)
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
            # DESCOBRE O TOTAL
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
                print(
                    f"Total de registros: {total_registros}"
                )

                print(
                    f"Total de páginas: {total_paginas}"
                )

                print()


            # ==========================================
            # SALVA OS REGISTROS
            # ==========================================

            for compra in registros:

                escritor.writerow({

                    "id_compra":
                        compra.get("idCompra"),

                    "numero_controle_pncp":
                        compra.get("numeroControlePNCP"),

                    "ano_compra_pncp":
                        compra.get("anoCompraPncp"),

                    "sequencial_compra_pncp":
                        compra.get("sequencialCompraPncp"),

                    "cnpj_orgao":
                        compra.get("orgaoEntidadeCnpj"),

                    "razao_social_orgao":
                        compra.get("orgaoEntidadeRazaoSocial"),

                    "esfera":
                        compra.get("orgaoEntidadeEsferaId"),

                    "poder":
                        compra.get("orgaoEntidadePoderId"),

                    "codigo_unidade":
                        compra.get("unidadeOrgaoCodigoUnidade"),

                    "nome_unidade":
                        compra.get("unidadeOrgaoNomeUnidade"),

                    "uf":
                        compra.get("unidadeOrgaoUfSigla"),

                    "municipio":
                        compra.get("unidadeOrgaoMunicipioNome"),

                    "codigo_ibge":
                        compra.get("unidadeOrgaoCodigoIbge"),

                    "numero_compra":
                        compra.get("numeroCompra"),

                    "codigo_modalidade":
                        compra.get("codigoModalidade"),

                    "modalidade":
                        compra.get("modalidadeNome"),

                    "srp":
                        compra.get("srp"),

                    "codigo_modo_disputa":
                        compra.get("codigoModoDisputa"),

                    "modo_disputa":
                        compra.get("modoDisputaNomePncp"),

                    "amparo_legal_codigo":
                        compra.get("amparoLegalCodigoPncp"),

                    "amparo_legal_nome":
                        compra.get("amparoLegalNome"),

                    "amparo_legal_descricao":
                        compra.get("amparoLegalDescricao"),

                    "informacao_complementar":
                        compra.get("informacaoComplementar"),

                    "processo":
                        compra.get("processo"),

                    "objeto_compra":
                        compra.get("objetoCompra"),

                    "existe_resultado":
                        compra.get("existeResultado"),

                    "orcamento_sigiloso_codigo":
                        compra.get("orcamentoSigilosoCodigo"),

                    "orcamento_sigiloso_descricao":
                        compra.get("orcamentoSigilosoDescricao"),

                    "situacao":
                        compra.get("situacaoCompraNomePncp"),

                    "tipo_instrumento_codigo":
                        compra.get(
                            "tipoInstrumentoConvocatorioCodigoPncp"
                        ),

                    "tipo_instrumento_nome":
                        compra.get(
                            "tipoInstrumentoConvocatorioNome"
                        ),

                    "valor_total_estimado":
                        compra.get("valorTotalEstimado"),

                    "valor_total_homologado":
                        compra.get("valorTotalHomologado"),

                    "data_inclusao":
                        compra.get("dataInclusaoPncp"),

                    "data_atualizacao":
                        compra.get("dataAtualizacaoPncp"),

                    "data_publicacao":
                        compra.get("dataPublicacaoPncp"),

                    "data_abertura_proposta":
                        compra.get(
                            "dataAberturaPropostaPncp"
                        ),

                    "data_encerramento_proposta":
                        compra.get(
                            "dataEncerramentoPropostaPncp"
                        ),

                    "contratacao_excluida":
                        compra.get("contratacaoExcluida")
                })

                total_baixados += 1
                total_geral += 1


            # ==========================================
            # MOSTRA PROGRESSO
            # ==========================================

            print(
                f"  Página {pagina} concluída | "
                f"{total_baixados}/{total_registros}"
            )


            # ==========================================
            # VERIFICA SE TERMINOU
            # ==========================================

            if not registros:
                break

            if total_baixados >= total_registros:
                break

            pagina += 1

            time.sleep(0.2)


        print()
        print(
            f"Modalidade {codigo_modalidade} concluída: "
            f"{total_baixados} registros"
        )


# ==========================================
# FINAL
# ==========================================

print()
print("====================================")
print("DOWNLOAD CONCLUÍDO!")
print("====================================")
print(f"Total geral baixado: {total_geral}")
print(f"Arquivo: {ARQUIVO_CSV}")
print("====================================")
