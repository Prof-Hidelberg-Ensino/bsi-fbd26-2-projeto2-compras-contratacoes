# Tutorial – Dashboard "compras públicas" no Metabase

Dados: view `contratacoes` (Recife + Petrolina + Caruaru + Belo Jardim), banco **Projeto FBD**.

Antes de começar: **Admin → Bancos de dados → Projeto FBD → Sincronizar esquema do banco de dados agora**
(para o Metabase enxergar a view `contratacoes`).

---

## Parte 1 – Criar as 9 perguntas (uma por arquivo .sql)

Para **cada** arquivo `card N - ....sql`:

1. **+ Novo → Consulta SQL**.
2. Escolha o banco **Projeto FBD**.
3. Abra o arquivo, copie **tudo** e cole no editor.
4. Rode com **Ctrl+Enter**.
5. No painel da direita aparece a variável **municipio**. Configure:
   - Tipo de variável: **Texto**
   - Etiqueta do widget de filtro: **Município**
   - Como filtrar: **Caixa de texto**
   - Pessoas podem escolher: **Um único valor**
6. Embaixo à esquerda, clique em **Visualização** e escolha o tipo da tabela abaixo.
7. Clique na **engrenagem** ao lado e faça os ajustes da tabela abaixo.
8. **Salvar** → use como nome o título do arquivo (ex.: "resposta da pergunta 6").

| Arquivo | Visualização | Ajustes (engrenagem) |
|---|---|---|
| card 1 - Resposta das perguntas 1-5 | **Tabela** | nada |
| card 2 - resposta da pergunta 6 | **Tabela** | nada |
| card 3 - resposta da pergunta 7 | **Tabela** | nada |
| card 4 - resposta das perguntas 8-9 | **Barra** | Dados: X = `municipio`, Y = `pct_vs_media`, cor **azul**. Exibir: ligar **Mostrar valores nos pontos de dados** |
| card 5 - resposta da pergunta 10 | **Linha** | Dados: X = `ano`, Y = `pct_vs_media_do_item`, cor azul. Exibir: ligar os **pontos** da linha |
| card 6 - resposta da pergunta 11 | **Linha horizontal** (ícone "Linha" com barras deitadas / *Row*) | Eixo = `fornecedor`, valor = `qtd_contratos`, cor **verde** |
| card 7 - resposta da pergunta 12 | **Tabela** | nada |
| card 8 - Resposta para o tema principal do readMe | **Barra** | X = `municipio`, Y = `pct_top5_fornecedores`, cor **amarela** |
| card 9 - resposta do readme sobre valor contratado vs valor estimado | **Combo** | X = `municipio`. Séries `itens` e `mediana_pct_vs_estimado` ambas como **barra**. Na série `mediana_pct_vs_estimado` → **Eixo Y: direito**. Cores roxo e lilás. Exibir: **Mostrar valores** |

Dica de cor: engrenagem → aba **Dados** → clique na bolinha colorida ao lado da série.

---

## Parte 2 – Montar o painel

1. **+ Novo → Painel** → nome **compras públicas** → Criar.
2. Clique no **lápis** (editar) → **+** (adicionar pergunta) e adicione as 9 perguntas.
3. Organize em **duas colunas de mesma largura** (arraste pelo título; redimensione pelo canto inferior direito):

```
| ESQUERDA                          | DIREITA                          |
|-----------------------------------|----------------------------------|
| Resposta das perguntas 1-5        | resposta da pergunta 6           |
| resposta da pergunta 7            | resposta das perguntas 8-9       |
| resposta da pergunta 11           | resposta da pergunta 10          |
| Tema principal do readMe          | resposta da pergunta 12          |
| Contratado vs estimado            |                                  |
```

4. Para mudar o título de um card no painel: passe o mouse no card (modo edição) → ícone de **paleta** → campo **Título**.

---

## Parte 3 – Filtro "Município"

1. Ainda editando, clique no ícone de **filtro** (funil) → **Texto ou categoria** → **É**.
2. Renomeie o filtro para **Município**.
3. Em cada um dos 9 cards aparece **Selecionar…** → escolha **municipio**.
4. Clique em **Concluído** e depois **Salvar**.

Teste: digite `PETROLINA` no filtro – todos os cards devem mostrar só Petrolina. Apague e voltam os 4 municípios.

---

## Parte 4 – Visual escuro e PDF

- Tema escuro: **avatar (canto superior direito) → Configurações da conta → Tema → Escuro**
  (se não existir na sua versão: compartilhe o painel por link público e adicione `#theme=night` ao final da URL).
- Exportar: abra o painel → **⋯** → **Baixar como PDF**.

---

## Problemas comuns

- **"Tabela contratacoes não existe"**: faça a sincronização do início ou confira se escolheu o banco **Projeto FBD**.
- **Card vazio**: deixe o filtro Município vazio e rode de novo.
- **Código do item com vírgula (10,049)**: use o SQL dos arquivos (já vem com `::text`).
- **Gráfico mostrando "2,023"** no ano: use o SQL do card 5 (o ano já sai como texto).
