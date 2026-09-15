import requests

URL = "https://dadosabertos.compras.gov.br/modulo-contratacoes/1_consultarContratacoes_PNCP_14133"

DATA_INICIAL = "2025-01-01"
DATA_FINAL = "2025-12-31"

print("Testando modalidades...\n")

for modalidade in range(1, 11):

    parametros = {
        "pagina": 1,
        "tamanhoPagina": 10,
        "dataPublicacaoPncpInicial": DATA_INICIAL,
        "dataPublicacaoPncpFinal": DATA_FINAL,
        "codigoModalidade": modalidade
    }

    try:

        resposta = requests.get(
            URL,
            params=parametros,
            timeout=30
        )

        print(f"Modalidade {modalidade} → HTTP {resposta.status_code}")

        if resposta.status_code != 200:
            print("Resposta da API:")
            print(resposta.text[:500])
            print()
            continue

        dados = resposta.json()

        total = dados.get("totalRegistros", 0)

        registros = dados.get("resultado", [])

        if registros:

            nome = registros[0].get(
                "modalidadeNome",
                "Nome não informado"
            )

            print(
                f"  {nome} → {total} registros"
            )

        else:

            print("  SEM REGISTROS")

        print()

    except Exception as erro:

        print(
            f"Modalidade {modalidade}: ERRO → {erro}\n"
        )