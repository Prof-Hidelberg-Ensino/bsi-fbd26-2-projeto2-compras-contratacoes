<div align="center">

# Compras e Contratações Públicas

**Preços, fornecedores e valores estimados e contratados em Pernambuco.**

![Projeto](https://img.shields.io/badge/Projeto-Acadêmico-2563eb?style=flat-square)
![Semestre](https://img.shields.io/badge/Semestre-2026.2-64748b?style=flat-square)

**Fundamentos de Bancos de Dados — FBD · Equipe 02**  
Bacharelado em Sistemas de Informação — UFRPE/UAST  
Professor: [Prof. Hidelberg O. Albuquerque](https://github.com/Prof-Hidelberg-Ensino)

[Visão geral](#visão-geral) • [Resultados](#resultados) • [Materiais](#materiais) • [Documentação](#documentação-e-apresentações) • [Execução](#como-executar) • [Equipe](#equipe) • [Licenciamento](#licença-e-distribuição)
</div>

---

## Visão geral

Preços, fornecedores e valores estimados e contratados em Pernambuco. Projeto acadêmico com dados públicos, voltado à organização relacional e à exploração de informações do domínio.

### Objetivos

- Comparar preços, concentração de fornecedores e diferenças entre valores estimados e contratados.
- Documentar o modelo de dados e os procedimentos de tratamento.
- Disponibilizar os resultados e materiais acadêmicos para consulta, respeitando as condições de uso dos dados.

## Resultados

Indicadores documentados pela equipe no README anterior (não auditados independentemente).

<div align="center">
<table>
  <tr>
    <td align="center" width="200"><h3>🗃️</h3><h2>669.542</h2>Contratações após deduplicação</td>
    <td align="center" width="200"><h3>📋</h3><h2>23</h2>Tabelas no esquema normalizado</td>
    <td align="center" width="200"><h3>📊</h3><h2>14</h2>Painéis descritos</td>
  </tr>
</table>
</div>

> [!NOTE]
> Este projeto foi desenvolvido para fins acadêmicos e possui caráter experimental.

## Materiais

### Fontes de dados

| Fonte / responsável | Cobertura | Acesso | Condições |
|---|---|---|---|
| Compras.gov.br / PNCP | 2023–2025; órgãos sediados em Belo Jardim, Caruaru, Petrolina e Recife. | [Portal oficial](https://dadosabertos.compras.gov.br/) | NI |

> [!IMPORTANT]
> Os dados utilizados estão sujeitos às condições de uso e distribuição estabelecidas pelas fontes originais.

### Ferramentas

![PostgreSQL](https://img.shields.io/badge/PostgreSQL-4169E1?style=flat-square&logo=postgresql&logoColor=white)
![SQL](https://img.shields.io/badge/SQL-336791?style=flat-square)
![Metabase](https://img.shields.io/badge/Metabase-509EE3?style=flat-square&logo=metabase&logoColor=white)
![Docker](https://img.shields.io/badge/Docker-2496ED?style=flat-square&logo=docker&logoColor=white)

## Documentação e apresentações

| Material | Acesso |
|---|---|
| Normalização | [Acessar](database/normalizacao_3fn.sql) |
| Entregável | [Acessar](docs/entregas/entregavel01.md) |
| Apresentações e vídeos | [Acessar](docs/apresentacoes/) |
| Ambiente do painel | [Acessar](Dashboard/Metabase_Docker/) |
| Documentação (entregas, modelagem, histórico) | [Acessar](docs/) |
| Dicionário de dados | [Acessar](docs/modelagem/dicionario_de_dados.md) |
| Resultados por município (Belo Jardim, Caruaru, Petrolina, Recife) | [Acessar](resultados/cidades/) |
| Dump SQL versionado (ver alerta em MUDANCAS_REORGANIZACAO.md) | [Acessar](data/dump/) |
| Dados CSV (link informado pela equipe) | [Drive](https://drive.google.com/drive/folders/1uB66dVWEF_OP5Q7iazDXkMDhjmTQ85Gk?usp=drive_link) |
| Dump SQL (revisar privacidade antes de redistribuir) | [Drive](https://drive.google.com/file/d/17t92u3nogQGu2oqnwKI-XQQuv8ZIAqcq/view?usp=drive_link) |
| DER | [Imagem](https://github.com/user-attachments/assets/5593468c-7859-4945-bd93-91f07fd8051d) |

## Estrutura do repositório

<!-- [ALTERADO 2026-12 reorganização: árvore atualizada para a estrutura final] -->

```text
.
├── Dashboard/Metabase_Docker/   # ambiente Metabase + PostgreSQL (docker-compose)
├── data/
│   ├── csv/                     # contratacoes_2023..2025.csv (LFS)
│   └── dump/                    # dumps SQL (revisar privacidade/tamanho)
├── database/                    # schema.sql e normalizacao_3fn.sql
├── docs/
│   ├── entregas/                # entregável 01 e fluxos do projeto
│   ├── modelagem/               # DER, dicionários, schema PNCP
│   ├── apresentacoes/           # slides e links de vídeo
│   └── historico/               # README original
├── resultados/cidades/          # consultas/resultados por município
├── scripts/                     # coleta de dados (PNCP)
├── LICENSE.md
├── MUDANCAS_REORGANIZACAO.md
└── README.md
```

## Como executar

```bash
git clone https://github.com/Prof-Hidelberg-Ensino/bsi-fbd26-2-projeto2-compras-contratacoes.git
cd bsi-fbd26-2-projeto2-compras-contratacoes
```


Restaurar o dump em PostgreSQL 17 ou 18. Executar `psql -U postgres -h localhost -d nome_do_banco -v ON_ERROR_STOP=1 -f database/normalizacao_3fn.sql` somente em ambiente de trabalho: o script recria o esquema compras. O link do dump está na documentação acima.

> [!TIP]
> Consulte os materiais técnicos para detalhes de carga e configuração. Não utilize credenciais reais em arquivos versionados.

## Limitações e desafios

2025 incompleto; órgãos de várias esferas; códigos de itens genéricos. O painel usa o esquema public, não o normalizado.

## Equipe

<table>
  <tr>
    <td align="center" width="180"><a href="https://github.com/PedroHRMM"><img src="https://github.com/PedroHRMM.png?size=120" width="90" alt="Foto de Pedro Henrique"></a><br><strong>Pedro Henrique</strong><br><a href="https://github.com/PedroHRMM">GitHub</a> · <a href="https://www.linkedin.com/in/pedro-henrique-38718b1b3/">LinkedIn</a></td>
    <td align="center" width="180"><a href="https://github.com/jegue-de-troia"><img src="https://github.com/jegue-de-troia.png?size=120" width="90" alt="Foto de Jeferson"></a><br><strong>Jeferson</strong><br><a href="https://github.com/jegue-de-troia">GitHub</a> · <a href="https://lnkd.in/p/daA6zaHj">LinkedIn</a></td>
    <td align="center" width="180"><a href="https://github.com/FilipeAraujo-exe"><img src="https://github.com/FilipeAraujo-exe.png?size=120" width="90" alt="Foto de Filipe Araújo"></a><br><strong>Filipe Araújo</strong><br><a href="https://github.com/FilipeAraujo-exe">GitHub</a> · <a href="https://www.linkedin.com/in/filipe-ara%C3%BAjo-423a612a0/">LinkedIn</a></td>
  </tr>
  <tr>
    <td align="center" width="180"><a href="https://github.com/RenallyNunes"><img src="https://github.com/RenallyNunes.png?size=120" width="90" alt="Foto de Renally Nunes"></a><br><strong>Renally Nunes</strong><br><a href="https://github.com/RenallyNunes">GitHub</a> · <a href="https://www.linkedin.com/in/renally-nunes-227a8b2b4/">LinkedIn</a></td>
    <td align="center" width="180"><a href="https://github.com/samuelport12"><img src="https://github.com/samuelport12.png?size=120" width="90" alt="Foto de Samuel Portugal"></a><br><strong>Samuel Portugal</strong><br><a href="https://github.com/samuelport12">GitHub</a> · <a href="https://www.linkedin.com/in/samuel-portugal-b20268334/">LinkedIn</a></td>
  </tr>
</table>

## Licença e distribuição

[![Licença](https://img.shields.io/badge/Licença-CC_BY--NC_4.0-lightgrey?style=flat-square&logo=creativecommons)](https://creativecommons.org/licenses/by-nc/4.0/deed.pt-br)

Todos os itens deste repositório — código-fonte, scripts, dados tratados, resultados, documentação e demais artefatos — são licenciados sob **Creative Commons Atribuição-NãoComercial 4.0 Internacional (CC BY-NC 4.0)**, com atribuição de autoria. Texto completo em [LICENSE.md](LICENSE.md).

> [!IMPORTANT]
> Dados e materiais de terceiros permanecem sujeitos às condições de suas respectivas fontes.

## Como citar

Pedro Henrique; Jeferson; Filipe Araújo; Renally Nunes; Samuel Portugal. **Compras e Contratações Públicas**. Projeto acadêmico de Fundamentos de Bancos de Dados, sob orientação do Prof. Hidelberg O. Albuquerque. UFRPE/UAST, 2026.

---
<div align="center">
<sub>Projeto acadêmico desenvolvido no âmbito das atividades de ensino.</sub>
</div>
