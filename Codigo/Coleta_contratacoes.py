
import requests
import csv
import time


# ==========================================
# CONFIGURAÇÕES
# ==========================================

# Aqui ficam as informações principais usadas para consultar a API.
# Você pode alterar o período, as modalidades, o tamanho da página
# e o local onde o arquivo CSV será salvo.

URL = "https://dadosabertos.compras.gov.br/modulo-contratacoes/1_consultarContratacoes_PNCP_14133"

DATA_INICIAL = "2024-01-01"
DATA_FINAL = "2024-12-31"

# Modalidades que possuem registros para o período escolhido.
MODALIDADES = [3, 5, 6, 7]

# Quantidade de registros que a API vai tentar trazer por página.
TAMANHO_PAGINA = 500

# Caminho onde o arquivo CSV final será criado.
ARQUIVO_CSV = "/home/jeferson/Downloads/contratacoes_2024.csv"


# ==========================================
# CAMPOS DO CSV
# ==========================================

# Aqui definimos os nomes das colunas que serão criadas no arquivo CSV.
# Cada uma delas vai receber uma informação vinda da API.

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

# Aqui o arquivo CSV é criado.
# O modo "w" faz com que ele seja escrito desde o começo.
# O utf-8-sig ajuda a evitar problemas com acentos ao abrir o arquivo.

with open(
    ARQUIVO_CSV,
    "w",
    newline="",
    encoding="utf-8-sig"
) as arquivo_csv:

    # Cria o responsável por escrever os dados no CSV.
    escritor = csv.DictWriter(
        arquivo_csv,
        fieldnames=colunas
    )

    # Cria a primeira linha do arquivo com os nomes das colunas.
    escritor.writeheader()

    # Guarda a quantidade total de registros baixados
    # considerando todas as modalidades.
    total_geral = 0


    # ==========================================
    # PERCORRE AS MODALIDADES
    # ==========================================

    # Aqui o script passa por cada modalidade definida acima.
    # Primeiro baixa todos os registros da modalidade 3,
    # depois da 5, depois da 6 e por último da 7.

    for codigo_modalidade in MODALIDADES:

        print()
        print("====================================")
        print(f"MODALIDADE {codigo_modalidade}")
        print("====================================")

        # A coleta de cada modalidade começa pela primeira página.
        pagina = 1

        # Ainda não sabemos quantos registros a API vai retornar.
        total_registros = None

        # Guarda quantos registros já foram baixados
        # dentro da modalidade atual.
        total_baixados = 0


        # ==========================================
        # PERCORRE AS PÁGINAS
        # ==========================================

        # Enquanto ainda existirem páginas para consultar,
        # o script continua fazendo novas requisições.

        while True:

            print(
                f"Baixando modalidade {codigo_modalidade} "
                f"- página {pagina}..."
            )

            # Esses são os parâmetros enviados para a API.
            # Eles definem a página, quantidade de registros,
            # período da consulta e modalidade pesquisada.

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

            # Faz a requisição para a API.
            # Se acontecer algum erro, o script espera 5 segundos
            # e tenta novamente sem encerrar a extração.

            try:

                resposta = requests.get(
                    URL,
                    params=parametros,
                    timeout=60
                )

                # Verifica se a API respondeu com algum erro HTTP.
                resposta.raise_for_status()

                # Converte a resposta JSON da API para Python.
                dados = resposta.json()

            except Exception as erro:

                print()
                print("ERRO AO CONSULTAR A API:")
                print(erro)
                print("Tentando novamente em 5 segundos...")

                time.sleep(5)

                # Volta para o início do while e tenta a mesma página novamente.
                continue


            # ==========================================
            # PEGA OS REGISTROS
            # ==========================================

            # Os registros das contratações ficam dentro de "resultado".
            # Caso a API não retorne esse campo, usamos uma lista vazia.

            registros = dados.get(
                "resultado",
                []
            )


            # ==========================================
            # DESCOBRE O TOTAL
            # ==========================================

            # Essa parte é executada somente na primeira página
            # de cada modalidade.
            # Aqui pegamos da API a quantidade total de registros
            # e de páginas que existem para aquela consulta.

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

            # Aqui cada contratação recebida da API é transformada
            # em uma linha do arquivo CSV.
            #
            # O .get() pega o valor correspondente dentro do JSON.
            # Se algum campo não existir, ele retorna None em vez
            # de fazer o programa parar.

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

                # Conta quantas contratações já foram salvas
                # na modalidade atual.
                total_baixados += 1

                # Também soma no contador geral de todas as modalidades.
                total_geral += 1


            # ==========================================
            # MOSTRA PROGRESSO
            # ==========================================

            # Mostra no terminal quantos registros já foram baixados
            # dentro da modalidade atual.

            print(
                f"  Página {pagina} concluída | "
                f"{total_baixados}/{total_registros}"
            )


            # ==========================================
            # VERIFICA SE TERMINOU
            # ==========================================

            # Se a API não retornou registros, não existem mais
            # dados para continuar baixando nessa modalidade.

            if not registros:
                break

            # Se a quantidade baixada já chegou ao total informado
            # pela API, a coleta dessa modalidade terminou.

            if total_baixados >= total_registros:
                break

            # Se ainda existem registros, passa para a próxima página.
            pagina += 1

            # Pequena pausa entre as requisições para não fazer
            # várias consultas seguidas na API.

            time.sleep(0.2)


        # Mostra no terminal o resultado da modalidade que acabou.
        print()
        print(
            f"Modalidade {codigo_modalidade} concluída: "
            f"{total_baixados} registros"
        )


# ==========================================
# FINAL
# ==========================================

# Quando todas as modalidades terminarem,
# mostra o total de registros baixados e o local do arquivo.

print()
print("====================================")
print("DOWNLOAD CONCLUÍDO!")
print("====================================")
print(f"Total geral baixado: {total_geral}")
print(f"Arquivo: {ARQUIVO_CSV}")
print("====================================")
