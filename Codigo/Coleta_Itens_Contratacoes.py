```python
import requests
import csv
import time


# ==========================================
# CONFIGURAÇÕES INICIAIS
# ==========================================
# Define o endereço do endpoint da API que será utilizado
# para consultar os itens das contratações públicas.
URL = "https://dadosabertos.compras.gov.br/modulo-contratacoes/2_consultarItensContratacoes_PNCP_14133"

# Define o período inicial e final utilizado na consulta.
# Neste caso, serão buscados dados referentes ao ano de 2023 que foi escolhido como inicial.
DATA_INICIAL = "2023-01-01"
DATA_FINAL = "2023-12-31"

# Define a quantidade máxima de registros solicitados 
# em cada página da consulta.
TAMANHO_PAGINA = 500

# Define o local e o nome do arquivo CSV que será criado
# para armazenar os dados obtidos da API.
ARQUIVO_CSV = "/home/jeferson/Downloads/itens_contratacoes_2024.csv"


# ==========================================
# CAMPOS DO ARQUIVO CSV
# ==========================================
# Define os nomes das colunas que serão utilizadas
# no arquivo CSV.
#
# Cada nome corresponde a uma informação retornada
# pela API e que será armazenada no arquivo.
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
# CRIAÇÃO E ABERTURA DO ARQUIVO CSV
# ==========================================
# Abre o arquivo CSV no modo de escrita.
#
# "w" permite criar um novo arquivo ou substituir
# um arquivo existente com o mesmo nome.
#
# newline="" evita a criação de linhas vazias
# entre os registros do CSV.
#
# encoding="utf-8-sig" permite que caracteres
# especiais sejam reconhecidos corretamente por
# programas como Excel e outros editores.
with open(
    ARQUIVO_CSV,
    "w",
    newline="",
    encoding="utf-8-sig"
) as arquivo_csv:

    # Cria o objeto responsável por escrever os
    # registros no arquivo CSV utilizando os nomes
    # definidos anteriormente na lista "colunas".
    escritor = csv.DictWriter(
        arquivo_csv,
        fieldnames=colunas
    )

    # Escreve a primeira linha do arquivo contendo
    # os nomes de todas as colunas.
    escritor.writeheader()


    # ==========================================
    # CONTROLE DA PAGINAÇÃO
    # ==========================================
    # Define a primeira página que será consultada.
    pagina = 1

    # Armazena a quantidade de registros que já foram
    # gravados no arquivo CSV durante a execução.
    total_geral = 0

    # Essas variáveis serão preenchidas depois que
    # a API informar a quantidade total de registros
    # e de páginas disponíveis.
    total_registros = None
    total_paginas = None


    # ==========================================
    # CONSULTA DE TODAS AS PÁGINAS
    # ==========================================
    # Mantém o programa executando enquanto existirem
    # páginas da API para consultar.
    while True:

        # Mostra no terminal qual página está sendo
        # processada naquele momento.
        print()
        print("------------------------------------------")
        print(f"Baixando página {pagina}...")
        print("------------------------------------------")


        # ==========================================
        # PARÂMETROS DA CONSULTA
        # ==========================================
        # Define os parâmetros enviados para a API.
        #
        # "pagina" controla qual página será consultada.
        #
        # "tamanhoPagina" define quantos registros serão
        # solicitados em cada página.
        #
        # "dataInclusaoPncpInicial" e
        # "dataInclusaoPncpFinal" definem o período
        # utilizado para filtrar os registros.
        parametros = {
            "pagina": pagina,
            "tamanhoPagina": TAMANHO_PAGINA,
            "dataInclusaoPncpInicial": DATA_INICIAL,
            "dataInclusaoPncpFinal": DATA_FINAL
        }


        # ==========================================
        # CONSULTA À API
        # ==========================================
        # Tenta realizar uma requisição HTTP GET para
        # o endpoint utilizando os parâmetros definidos.
        #
        # O timeout de 120 segundos estabelece um limite
        # de espera para a resposta da API.
        try:

            resposta = requests.get(
                URL,
                params=parametros,
                timeout=120
            )

            # Verifica se a API retornou algum erro HTTP.
            # Caso exista um erro, uma exceção será gerada
            # e o programa entrará no bloco "except".
            resposta.raise_for_status()

            # Converte a resposta recebida da API, que está
            # em formato JSON, para uma estrutura que
            # pode ser manipulada pelo Python.
            dados = resposta.json()


        # ==========================================
        # TRATAMENTO DE ERROS DA CONSULTA
        # ==========================================
        # Caso aconteça algum erro durante a requisição,
        # o erro é armazenado na variável "erro".
        except Exception as erro:

            # Informa no terminal que ocorreu um problema
            # durante a consulta.
            print()
            print("ERRO AO CONSULTAR A API:")
            print(erro)
            print()

            # Informa que o programa aguardará alguns segundos
            # antes de tentar realizar a mesma consulta novamente.
            print("Tentando novamente em 5 segundos...")

            # Aguarda cinco segundos antes de repetir
            # a tentativa de consulta.
            time.sleep(5)

            # Volta para o início do "while", repetindo
            # a consulta da mesma página.
            continue


        # ==========================================
        # OBTENÇÃO DOS REGISTROS
        # ==========================================
        # A API retorna os registros dentro da chave
        # "resultado".
        #
        # Caso essa chave não exista, uma lista vazia
        # será utilizada para evitar erros no programa.
        registros = dados.get(
            "resultado",
            []
        )


        # ==========================================
        # OBTENÇÃO DO TOTAL DE REGISTROS E PÁGINAS
        # ==========================================
        # Essas informações são obtidas apenas na primeira
        # consulta, pois os valores são suficientes para
        # controlar todo o processo de paginação.
        if total_registros is None:

            # Obtém da resposta da API a quantidade total
            # de registros disponíveis para a consulta.
            total_registros = dados.get(
                "totalRegistros",
                0
            )

            # Obtém da resposta da API a quantidade total
            # de páginas necessárias para consultar todos
            # os registros.
            total_paginas = dados.get(
                "totalPaginas",
                0
            )

            # Mostra no terminal as informações fornecidas
            # pela API.
            print()
            print(f"Total de registros: {total_registros}")
            print(f"Total de páginas: {total_paginas}")
            print()


        # ==========================================
        # GRAVAÇÃO DOS REGISTROS NO CSV
        # ==========================================
        # Percorre cada item retornado pela API.
        #
        # Para cada item, os dados são associados às
        # respectivas colunas do arquivo CSV.
        for item in registros:

            # Escreve uma nova linha no arquivo CSV,
            # relacionando cada coluna com o campo
            # correspondente retornado pela API.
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

            # Aumenta o contador sempre que um registro
            # é gravado no arquivo CSV.
            total_geral += 1


        # ==========================================
        # EXIBIÇÃO DO PROGRESSO
        # ==========================================
        # Mostra no terminal a página que acabou de ser
        # processada e a quantidade de registros que já
        # foram gravados em relação ao total informado
        # pela API.
        print(
            f"Página {pagina} concluída | "
            f"{total_geral}/{total_registros} registros"
        )


        # ==========================================
        # VERIFICAÇÃO DO FINAL DA CONSULTA
        # ==========================================
        # Caso a API não retorne nenhum registro,
        # significa que não existem mais dados para
        # serem processados.
        if not registros:
            break

        # Caso a página atual seja a última página
        # informada pela API, encerra o processo.
        if pagina >= total_paginas:
            break

        # Avança para a próxima página da API.
        pagina += 1

        # Aguarda um pequeno intervalo antes da próxima
        # requisição para evitar enviar requisições
        # continuamente para a API.
        time.sleep(0.2)


# ==========================================
# FINALIZAÇÃO
# ==========================================
# Informa no terminal que o processo de coleta
# e gravação dos dados foi concluído.
print()
print("==========================================")
print("DOWNLOAD CONCLUÍDO!")
print("==========================================")

# Exibe a quantidade total de registros gravados
# no arquivo CSV.
print(f"Total baixado: {total_geral}")

# Exibe o caminho onde o arquivo CSV foi salvo.
print(f"Arquivo: {ARQUIVO_CSV}")

print("==========================================")
```
