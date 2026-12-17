# PT-02 — Revalidação do DDL do MM-MOD-008 no PostgreSQL 18

| Campo | Valor |
|---|---|
| Pendência | **PT-02** (MM-MOD-009 §19.2) — **aberta** até a análise do relatório |
| Estratégia | **R1**: imagem oficial `postgres:18` em contêiner descartável, executada pelo Igor |
| Origem | AD-04 / ADR-004 |
| Documentos validados (somente leitura) | `docs/03-modelagem/modelo-fisico/MM-MOD-008_Modelo_Fisico.sql` e `MM-MOD-008_testes_validacao.sql` |
| Data de preparação | 24/11/2026 |

## 1. O que o script faz

Repete no PostgreSQL 18 as mesmas etapas da validação feita em PostgreSQL 16 (MM-MOD-008 §16), sem alterar nenhum documento:

| Etapa | Conteúdo | Resultado esperado |
|---|---|---|
| 0 | Confere a presença dos arquivos e os **SHA-256** do DDL e dos testes; confere o Docker | Hashes iguais aos registrados no MM-MOD-008 §16.1; caso contrário, **nada é executado** |
| Preparação | Baixa/usa `postgres:18`, registra o *digest* da imagem, cria o contêiner e registra `version()` | Versão principal `18` |
| 1 | Executa o DDL em banco vazio com `ON_ERROR_STOP=1` | Código de saída 0 |
| 2 | Reexecuta o DDL no mesmo banco | Falha visível (`relation "account" already exists`), código 3 |
| 3 | Consultas de catálogo (as mesmas do apêndice das evidências do MM-MOD-008) e resumo numérico | 12 tabelas, 57 colunas, 41 `NOT NULL`, 12 PK (2 compostas), 4 UNIQUE, 13 FK (3 compostas), 8 CHECK, 10 `RESTRICT`, 3 `NO ACTION`, 23 índices (7 adicionais), 0 ENUM, 0 DEFAULT, tipos FK compatíveis |
| 4 | Os **49 testes** de `MM-MOD-008_testes_validacao.sql` (P01–P11 e N01–N38), executados sem nenhuma alteração | 49 PASSOU, 0 FALHOU, código 0 |
| 5 | Prova da DLR-02: sem o CHECK, a FK composta aceitaria um administrador (transação desfeita) | `RESULTADO=ACEITA_SEM_CHECK` e CHECK ainda existente |
| 6 | Verificação do próprio mecanismo de teste | S01 e S02 detectados como falha |
| 7 | Dados remanescentes após os testes | `linhas_remanescentes=0` |
| Encerramento | Remove o contêiner e confirma a remoção; grava o relatório | Contêiner removido |

## 2. Arquivos desta pasta

| Arquivo | Finalidade |
|---|---|
| `validar-ddl-pg18.ps1` | Script de execução (PowerShell 5.1 ou 7) |
| `sql/consultas_catalogo.sql` | Etapa 3 — cópia literal das consultas do apêndice de `MM-MOD-008_evidencias_validacao.txt` |
| `sql/resumo_verificacao.sql` | Etapa 3 — métricas `chave=valor` comparadas automaticamente |
| `sql/prova_check_learner.sql` | Etapa 5 |
| `sql/verificacao_harness.sql` | Etapa 6 — funções de teste copiadas literalmente de `MM-MOD-008_testes_validacao.sql` |
| `sql/linhas_remanescentes.sql` | Etapa 7 |
| `resultados/` | Criada pelo script; recebe `relatorio-pg18-AAAAMMDD-HHMMSS.txt` |

## 3. Garantias e conferências feitas antes da entrega

| # | Conferência pedida | Como é garantido | Situação |
|---|---|---|---|
| 1 | O DDL corresponde exatamente ao MM-MOD-008 | O script **usa os arquivos originais** (não cópias), montados somente leitura, e aborta antes de criar o contêiner se o SHA-256 diferir de `D5FB8890…AD5A5` (DDL) ou `60C8C798…50EE` (testes) | Hashes conferidos nos arquivos do seu computador em 24/11/2026 |
| 2 | Os 49 testes estão completos e reproduzem os cenários documentados | O arquivo de testes é o **original** do MM-MOD-008 (hash conferido); contém exatamente os IDs P01–P11 e N01–N38, nos grupos do MM-MOD-008 §16.4; o script exige 49 linhas PASSOU e 0 FALHOU | Conferido |
| 3 | O script não modifica arquivos originais nem dados de outros bancos | Montagens `readonly`; **nenhuma porta publicada** (o contêiner não acessa nem é acessado por outros bancos da máquina); banco de teste existe só dentro do contêiner; único arquivo gravado é o relatório em `resultados/` | Conferido por revisão |
| 4 | O contêiner é descartável e removido mesmo em falha | Criado com `--rm`; `docker rm --force` no bloco `finally` (executa também em erro e Ctrl+C); a remoção é verificada e registrada | Conferido por revisão |
| 5 | O relatório registra a versão exata e os resultados | Registra `version()`, `server_version`, *digest* da imagem, versão do Docker, hashes, saída integral de cada etapa e um resumo PASSOU/FALHOU por critério | Conferido por revisão |

**Limite desta conferência:** as etapas SQL 1 a 7 foram executadas com sucesso contra PostgreSQL 16 no ambiente de preparação, produzindo exatamente os resultados esperados. **O script PowerShell e a execução com Docker não puderam ser executados nesse ambiente** (sem PowerShell e sem Docker em funcionamento); foram conferidos por revisão. Se algo falhar na sua máquina, o relatório registrará o ponto exato.

**O que o script altera no seu ambiente Docker:** baixa a imagem `postgres:18` (se ainda não existir) e cria/remove um contêiner temporário. A imagem permanece no Docker (útil para o desenvolvimento); para removê-la: `docker image rm postgres:18`.

## 4. Como executar (PowerShell)

1. Abra o **Docker Desktop** e aguarde até ele indicar que está em execução.
2. Abra o **PowerShell** (não precisa ser como administrador).
3. Vá até esta pasta:

   ```powershell
   cd "$HOME\Documents\Projetos\mergeMentor\docs\04-arquitetura\validacao-pg18"
   ```

4. Execute o script:

   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File .\validar-ddl-pg18.ps1
   ```

   `-ExecutionPolicy Bypass` vale **somente para esta execução**; não altera a configuração do Windows. Se você usa PowerShell 7, pode trocar `powershell` por `pwsh`.

5. Ao final, o terminal mostra `RESULTADO GERAL` e o caminho do relatório. Código de saída: `0` = todos os critérios atendidos; `1` = algum critério falhou; `2` = pré-condição não atendida (nada foi executado no Docker).
6. **Envie o arquivo** `resultados\relatorio-pg18-AAAAMMDD-HHMMSS.txt` (ou cole o conteúdo) para análise. A PT-02 só será registrada como concluída após essa análise.

**Se a execução for interrompida de forma abrupta** (por exemplo, fechando a janela), confira se sobrou algum contêiner:

```powershell
docker ps --all --filter "label=mergementor.validacao=pt02-pg18"
docker rm --force <nome-do-conteiner>
```

## 5. Registro

O resultado será registrado no **MM-MOD-009** (§16.1 e §19.2). O **MM-MOD-008 não será alterado**. Enquanto a análise não for concluída, permanece válida a limitação: o DDL está validado somente no PostgreSQL 16.
