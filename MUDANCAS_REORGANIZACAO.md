# Mudanças da reorganização (2026-12)

Nada foi excluído. Movimentações feitas com `git mv`; sem commit/push.

## (a) Movimentações (origem → destino)

| Origem | Destino |
|---|---|
| entregavel01.md | docs/entregas/entregavel01.md |
| Docs/FluxoDoProjeto.md | docs/entregas/FluxoDoProjeto.md |
| Docs/fluxoProjeto2Fase.md | docs/entregas/fluxoProjeto2Fase.md |
| Docs/DER.png | docs/modelagem/DER.png |
| Docs/schema_pncp.md | docs/modelagem/schema_pncp.md |
| Docs/dicionario_completo_todos_atributos_der_atualizado.xlsx | docs/modelagem/ (mesmo nome) |
| Docs/apresentacao/dicionario_dados.md | docs/modelagem/dicionario_dados.md |
| documentacao/dicionario_de_dados.md | docs/modelagem/dicionario_de_dados.md |
| Docs/apresentacao/ApresentacaoFaseIICompraseContratacoesPublicas.pdf | docs/apresentacoes/ (mesmo nome) |
| Docs/apresentacao/Apresentacao_Fase01_Compras_Contratacoes_Publicas.pptx.pdf | docs/apresentacoes/ (mesmo nome) |
| Apresentação/Video-apresentacao-FDB | docs/apresentacoes/Video-apresentacao-FDB |
| Apresentação/Video_apresentacao_fase2.md | docs/apresentacoes/Video_apresentacao_fase2.md |
| Codigo/ (3 .py) | scripts/ |
| Dados/ (3 CSV, LFS) | data/csv/ |
| dump/ (2 .sql) | data/dump/ |
| cidades/ (Belo Jardim, Caruaru, Petrolina, Recife; nomes mantidos, com espaços/acentos) | resultados/cidades/ |
| README.md (original) | copiado para docs/historico/README-original.md |
| (novo) | README.md (novo), MUDANCAS_REORGANIZACAO.md |

Mantidos no lugar: Dashboard/Metabase_Docker (docker-compose usa só caminhos internos relativos; nenhum ajuste necessário), database/, LICENSE.md, .gitattributes (padrão `*.csv` LFS é genérico; não alterado). Pastas vazias antigas (Docs, documentacao, Apresentação) removidas com rmdir (só vazias). Docs/ e docs/ (diferença de caixa) unificadas em docs/.

## (b) Edições de conteúdo

- README.md: substituído pelo novo README; links relativos e árvore atualizados; marcadores [PENDÊNCIA]/[LICENÇA ESCOLHIDA PELA EQUIPE] preservados.
- docs/entregas/entregavel01.md: caminho da imagem do DER (`Docs/DER.png` → `../modelagem/DER.png`) e caminhos do dump (`dump/` → `data/dump/`), com comentário `[ALTERADO 2026-12 reorganização]`.
- scripts/*.py: não editados (compilação verificada sem executar).

## (c) Dúvidas para o professor

- Dump versionado no Git: manter ou retirar do GitHub no longo prazo (um dos dumps contém "todos os municípios" e tem modificação não commitada anterior à reorganização).
- Licença do código, pasta LICENSES/ (não criada), LICENSE.md existente a conferir.
- docs/entregas/entregavel01.md não é um README; confirmar se fluxos (FluxoDoProjeto, fluxoProjeto2Fase) pertencem a entregas.
- docs/modelagem/dicionario_dados.md e dicionario_de_dados.md são arquivos distintos (possível duplicidade de conteúdo); mantidos ambos.
- scripts/ nomeados com maiúsculas/hífen (Coleta_contratacoes.py, testar-modalidade.py): não renomeados.
- resultados/cidades contém arquivos sem extensão e com nomes longos/acentuados; não renomeados.

## (d) Alertas de segurança/privacidade

- data/dump/*.sql: dumps completos do banco versionados (possíveis dados pessoais/de terceiros; um é grande). Recomenda-se mantê-los fora do GitHub.
- Dashboard/Metabase_Docker/docker-compose.yml: senha padrão do PostgreSQL em texto (credencial de exemplo/desenvolvimento).
- Dashboard/Metabase_Docker/metabase-data/metabase.db: banco interno do Metabase versionado (pode conter configurações/usuários); postgres-init/*.sql.gz com dados.
- scripts/Coleta_*.py contêm caminhos absolutos de usuário (`/home/jeferson/Downloads/...`) para saída CSV (não editados; quebrarão em outras máquinas).
- data/csv/*.csv são ponteiros LFS (git-lfs não instalado aqui).

## (e) Observações técnicas

- scripts/Coleta_Itens_Contratacoes.py falha na compilação: a linha 1 contém uma cerca markdown (```python) já existente no original. Não corrigido (preservar conteúdo); sugerir correção à equipe.
- O dump "todos os municipios" já constava como modificado (não commitado) antes da reorganização; foi movido com essa modificação pendente (e aviso de CRLF→LF do .gitattributes).

## (f) Segunda rodada (decisões do professor, 2026-12)
| Origem | Destino |
|---|---|
| docs/modelagem/dicionario_dados.md | docs/historico/dicionario_dados_COPIA_IDENTICA.md (idêntico byte a byte a docs/modelagem/dicionario_de_dados.md, conferido com cmp) |

Decisões:
- Dumps (data/dump/, 7 KB e 3,3 MB) mantidos versionados, com aviso de privacidade no README.
- scripts/Coleta_Itens_Contratacoes.py mantido como está (não compila por cerca markdown na linha 1): pendência da equipe.
- LICENSE.md (CC BY-NC 4.0 para todo o trabalho) mantido sem alteração. Diverge do README novo (licenciamento diferenciado: dados CC BY-NC; código a escolher). Decisão de licença do código e pasta LICENSES/ seguem pendentes com o professor.

## (z) Licença (decisão do professor, 2026-12)
- Adotada a CC BY-NC 4.0 para TODOS os itens (código e demais artefatos), a partir de `modelo_LICENSE.md` adaptado (o modelo previa MIT para o código; substituída pela CC BY-NC 4.0).
- Novo `LICENSE.md` na raiz; seção "Licença e distribuição" do README reescrita; marcadores `[LICENÇA ESCOLHIDA PELA EQUIPE]` e `[PENDÊNCIA: adicionar pasta LICENSES]` resolvidos. Pasta `LICENSES/` não é necessária.
- `LICENSE.md` anterior preservado em `docs/historico/LICENSE-original.md`.

## (zz) Pendências do README resolvidas (decisão do professor, 2026-12)
- Equipe: nomes, GitHub, LinkedIn e fotos (avatar público do GitHub) preenchidos a partir de `equipes.md`; contribuições mantidas apenas onde já constavam no README anterior (demais omitidas). Seção "Como citar" atualizada com os nomes da equipe.
- Removidos: badge "Status" (A validar/Em desenvolvimento), linha "Outros slides / vídeo da etapa 2", comentários de revisão e marcadores `[PENDÊNCIA: ...]`. Condições da fonte e data de extração: `NI` (não informado).
- Os alunos não farão novas modificações; os demais itens "pendentes" deste arquivo (seções c/d/e) permanecem apenas como registro histórico.
