import requests


# ==========================================
# CONFIGURAÇÕES
# ==========================================

# Endereço da API que será consultada.
# Neste caso, estamos usando o endpoint que consulta
# as contratações realizadas.

URL = "https://dadosabertos.compras.gov.br/modulo-contratacoes/1_consultarContratacoes_PNCP_14133"

# Define o período que será usado no teste.
# Aqui estamos verificando quais modalidades possuem
# registros publicados durante o ano de 2025.

DATA_INICIAL = "2025-01-01"
DATA_FINAL = "2025-12-31"


# ==========================================
# INÍCIO DO TESTE
# ==========================================

print("Testando modalidades...\n")


# ==========================================
# TESTA AS MODALIDADES
# ==========================================

# A API utiliza um código numérico para identificar cada modalidade.
# Aqui vamos testar os códigos de 1 até 10.
#
# O range(1, 11) vai gerar:
# 1, 2, 3, 4, 5, 6, 7, 8, 9 e 10.

for modalidade in range(1, 11):


    # ==========================================
    # DEFINE OS PARÂMETROS DA CONSULTA
    # ==========================================

    # Esses são os dados enviados para a API.
    # Estamos consultando somente a primeira página e 10 registros,
    # pois o objetivo aqui não é baixar tudo.
    #
    # Queremos apenas descobrir se aquela modalidade possui registros
    # e, caso tenha, descobrir também o total disponível.

    parametros = {
        "pagina": 1,
        "tamanhoPagina": 10,
        "dataPublicacaoPncpInicial": DATA_INICIAL,
        "dataPublicacaoPncpFinal": DATA_FINAL,
        "codigoModalidade": modalidade
    }


    # ==========================================
    # FAZ A CONSULTA NA API
    # ==========================================

    # Tenta fazer a requisição para a API usando os parâmetros
    # definidos acima.

    try:

        resposta = requests.get(
            URL,
            params=parametros,
            timeout=30
        )


        # ==========================================
        # MOSTRA O STATUS DA REQUISIÇÃO
        # ==========================================

        # Mostra o código HTTP retornado pela API.
        #
        # O código 200 significa que a consulta foi realizada
        # normalmente.

        print(
            f"Modalidade {modalidade} → "
            f"HTTP {resposta.status_code}"
        )


        # ==========================================
        # VERIFICA SE A API RESPONDEU CORRETAMENTE
        # ==========================================

        # Se a API retornar um código diferente de 200,
        # mostramos parte da resposta para ajudar a identificar
        # o motivo do erro.

        if resposta.status_code != 200:

            print("Resposta da API:")
            print(resposta.text[:500])
            print()

            # Como essa modalidade apresentou erro,
            # passa para a próxima modalidade.

            continue


        # ==========================================
        # CONVERTE A RESPOSTA PARA PYTHON
        # ==========================================

        # A API retorna os dados em formato JSON.
        # Aqui transformamos essa resposta em um objeto Python
        # para conseguir acessar os campos retornados.

        dados = resposta.json()


        # ==========================================
        # PEGA A QUANTIDADE TOTAL
        # ==========================================

        # A API informa quantos registros existem para aquela
        # modalidade no período pesquisado.
        #
        # Se o campo não existir, usamos 0 como padrão.

        total = dados.get(
            "totalRegistros",
            0
        )


        # ==========================================
        # PEGA OS REGISTROS DA RESPOSTA
        # ==========================================

        # Aqui pegamos a lista de registros retornada pela API.
        #
        # Como estamos buscando apenas 10 registros,
        # no máximo esses 10 aparecerão aqui.

        registros = dados.get(
            "resultado",
            []
        )


        # ==========================================
        # VERIFICA SE EXISTEM REGISTROS
        # ==========================================

        # Se a lista possuir algum registro, significa que
        # a modalidade possui dados para o período pesquisado.

        if registros:


            # ==========================================
            # PEGA O NOME DA MODALIDADE
            # ==========================================

            # O código da modalidade sozinho não é muito fácil
            # de entender.
            #
            # Por isso pegamos o nome da modalidade diretamente
            # do primeiro registro retornado pela API.

            nome = registros[0].get(
                "modalidadeNome",
                "Nome não informado"
            )


            # Mostra o nome da modalidade e a quantidade
            # total de registros encontrados.

            print(
                f"  {nome} → {total} registros"
            )


        else:

            # Se a lista estiver vazia, significa que a API
            # não encontrou registros para aquela modalidade
            # dentro do período informado.

            print("  SEM REGISTROS")


        # Pula uma linha no terminal para deixar o resultado
        # de cada modalidade mais organizado.

        print()


    # ==========================================
    # TRATA ERROS DURANTE A CONSULTA
    # ==========================================

    # Se acontecer algum problema durante a requisição,
    # como erro de conexão, timeout ou problema ao interpretar
    # a resposta, o programa mostra o erro e continua testando
    # as próximas modalidades.

    except Exception as erro:

        print(
            f"Modalidade {modalidade}: "
            f"ERRO → {erro}\n"
        )
