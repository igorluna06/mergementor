#Requires -Version 5.1
<#
.SYNOPSIS
  MergeMentor - PT-02 (MM-MOD-009): revalidacao do DDL do MM-MOD-008 no PostgreSQL 18.

.DESCRIPTION
  Executa, em um conteiner Docker DESCARTAVEL baseado EXCLUSIVAMENTE na imagem
  oficial "postgres:18", as mesmas etapas da validacao registrada no MM-MOD-008
  (PostgreSQL 16) e grava um relatorio em .\resultados\.

  Garantias:
  - Os arquivos do MM-MOD-008 sao montados SOMENTE LEITURA no conteiner e
    conferidos por SHA-256 antes de qualquer execucao.
  - Nenhuma porta e publicada: o conteiner nao alcanca nem e alcancado por
    outros bancos da maquina. O banco de teste existe somente dentro dele.
  - O conteiner e removido no bloco "finally", inclusive em caso de erro ou
    Ctrl+C, e foi criado com --rm.
  - O unico arquivo criado fora do conteiner e o relatorio em .\resultados\.

  Codigo de saida: 0 = todos os criterios atendidos; 1 = algum criterio falhou;
  2 = pre-condicao nao atendida (nada foi executado no Docker).

.NOTES
  Uso: ver README.md desta pasta.
#>

$ErrorActionPreference = 'Stop'
Set-StrictMode -Version 2.0

# ---------------------------------------------------------------------------
# Configuracao fixa (nao parametrizavel de proposito)
# ---------------------------------------------------------------------------
$Image          = 'postgres:18'
$DbName         = 'mm008_pt02'
$ExpectedDdlSha = 'D5FB8890CF2AC3A91B8A242715E9BFCD13CD9B5D033FEC60C521A3CDB77AD5A5'
$ExpectedTstSha = '60C8C798A3917541DEC0D35661A8ED707CB3C95A4FF53AF02A0FC58C4C9950EE'

# Valores esperados: MM-MOD-008 secao 1 e secao 16.3 (validacao em PostgreSQL 16)
$ExpectedSummary = [ordered]@{
  'tabelas' = '12'; 'colunas' = '57'; 'colunas_not_null' = '41';
  'colunas_uuid' = '24'; 'colunas_varchar' = '14'; 'colunas_text' = '12';
  'colunas_timestamptz' = '5'; 'colunas_boolean' = '1'; 'colunas_integer' = '1';
  'primary_keys' = '12'; 'primary_keys_compostas' = '2'; 'unique' = '4';
  'foreign_keys' = '13'; 'foreign_keys_compostas' = '3'; 'check' = '8';
  'on_delete_restrict' = '10'; 'on_delete_no_action' = '3';
  'on_delete_cascade_ou_set' = '0'; 'on_update_no_action' = '13';
  'fk_tipos_incompativeis' = '0'; 'indices_total' = '23';
  'indices_adicionais' = '7'; 'tipos_enum' = '0'; 'colunas_com_default' = '0'
}

$ScriptDir     = $PSScriptRoot
$RepoRoot      = (Resolve-Path (Join-Path $ScriptDir '..\..\..')).Path
$ModeloFisico  = Join-Path $RepoRoot 'docs\03-modelagem\modelo-fisico'
$DdlFile       = Join-Path $ModeloFisico 'MM-MOD-008_Modelo_Fisico.sql'
$TestFile      = Join-Path $ModeloFisico 'MM-MOD-008_testes_validacao.sql'
$SqlDir        = Join-Path $ScriptDir 'sql'
$ResultDir     = Join-Path $ScriptDir 'resultados'
$Stamp         = Get-Date -Format 'yyyyMMdd-HHmmss'
$ReportFile    = Join-Path $ResultDir ("relatorio-pg18-$Stamp.txt")
$ContainerName = 'mm008-pg18-validacao-' + ([guid]::NewGuid().ToString('N').Substring(0, 8))
$Label         = 'mergementor.validacao=pt02-pg18'

$Report   = New-Object System.Collections.Generic.List[string]
$Criteria = New-Object System.Collections.Generic.List[object]
$ContainerCreated = $false
$PreconditionFailed = $false
$OriginalOutputEncoding = [Console]::OutputEncoding

function Add-Report([string]$Text) {
  $Report.Add($Text)
  Write-Host $Text
}

function Add-Criterion([string]$Name, [string]$Expected, [string]$Obtained) {
  $ok = ($Expected -eq $Obtained)
  $Criteria.Add([pscustomobject]@{ Criterio = $Name; Esperado = $Expected; Obtido = $Obtained; Resultado = $(if ($ok) { 'PASSOU' } else { 'FALHOU' }) })
  $mark = $(if ($ok) { 'PASSOU' } else { 'FALHOU' })
  Add-Report ("  [{0}] {1}: esperado={2} obtido={3}" -f $mark, $Name, $Expected, $Obtained)
}

# Executa docker sem que mensagens em stderr interrompam o script.
function Invoke-Docker([string[]]$Arguments) {
  $previous = $ErrorActionPreference
  $ErrorActionPreference = 'Continue'
  try {
    $lines = & docker @Arguments 2>&1 | ForEach-Object { "$_" }
    $code = $LASTEXITCODE
  } finally {
    $ErrorActionPreference = $previous
  }
  if ($null -eq $lines) { $lines = @() }
  return [pscustomobject]@{ ExitCode = $code; Lines = @($lines); Text = (@($lines) -join [Environment]::NewLine) }
}

# psql dentro do conteiner, sem ler ~/.psqlrc (-X), usuario do conteiner.
function Invoke-Psql([string[]]$PsqlArguments) {
  $base = @('exec', $ContainerName, 'psql', '-X', '-U', 'postgres', '-d', $DbName)
  return Invoke-Docker ($base + $PsqlArguments)
}

function Write-ReportFile {
  if (-not (Test-Path $ResultDir)) { New-Item -ItemType Directory -Path $ResultDir | Out-Null }
  $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
  [System.IO.File]::WriteAllLines($ReportFile, $Report, $utf8NoBom)
}

try {
  [Console]::OutputEncoding = [System.Text.Encoding]::UTF8

  Add-Report 'MergeMentor - PT-02 (MM-MOD-009): revalidacao do DDL do MM-MOD-008 no PostgreSQL 18'
  Add-Report ('Data/hora local: ' + (Get-Date -Format 'yyyy-MM-dd HH:mm:ss zzz'))
  Add-Report ('Maquina: ' + $env:COMPUTERNAME + ' | PowerShell ' + $PSVersionTable.PSVersion.ToString())
  Add-Report ('Imagem exigida: ' + $Image + ' (imagem oficial do Docker Hub)')
  Add-Report ('Conteiner descartavel: ' + $ContainerName + ' | sem portas publicadas | rotulo ' + $Label)
  Add-Report ''

  # -------------------------------------------------------------------------
  Add-Report '############ ETAPA 0 - Pre-condicoes (nada e executado no Docker antes disto) ############'
  foreach ($f in @($DdlFile, $TestFile,
                   (Join-Path $SqlDir 'consultas_catalogo.sql'),
                   (Join-Path $SqlDir 'resumo_verificacao.sql'),
                   (Join-Path $SqlDir 'prova_check_learner.sql'),
                   (Join-Path $SqlDir 'verificacao_harness.sql'),
                   (Join-Path $SqlDir 'linhas_remanescentes.sql'))) {
    if (-not (Test-Path -LiteralPath $f -PathType Leaf)) {
      Add-Report ('ERRO: arquivo nao encontrado: ' + $f)
      $PreconditionFailed = $true
    }
  }
  if ($PreconditionFailed) { throw 'Pre-condicao nao atendida: arquivos ausentes.' }

  $ddlSha = (Get-FileHash -LiteralPath $DdlFile -Algorithm SHA256).Hash
  $tstSha = (Get-FileHash -LiteralPath $TestFile -Algorithm SHA256).Hash
  Add-Report ('SHA-256 MM-MOD-008_Modelo_Fisico.sql     : ' + $ddlSha)
  Add-Report ('SHA-256 MM-MOD-008_testes_validacao.sql  : ' + $tstSha)
  Add-Criterion 'DDL identico ao registrado no MM-MOD-008 (SHA-256)' $ExpectedDdlSha $ddlSha
  Add-Criterion 'Testes identicos aos registrados no MM-MOD-008 (SHA-256)' $ExpectedTstSha $tstSha
  if ($ddlSha -ne $ExpectedDdlSha -or $tstSha -ne $ExpectedTstSha) {
    $PreconditionFailed = $true
    throw 'Pre-condicao nao atendida: os arquivos do MM-MOD-008 nao correspondem aos hashes registrados. Nada foi executado.'
  }
  foreach ($s in (Get-ChildItem -LiteralPath $SqlDir -Filter '*.sql' | Sort-Object Name)) {
    Add-Report ('SHA-256 sql\' + $s.Name + ' : ' + (Get-FileHash -LiteralPath $s.FullName -Algorithm SHA256).Hash)
  }

  $dv = Invoke-Docker @('version', '--format', 'Cliente {{.Client.Version}} | Servidor {{.Server.Version}} | {{.Server.Os}}/{{.Server.Arch}}')
  if ($dv.ExitCode -ne 0) {
    Add-Report $dv.Text
    $PreconditionFailed = $true
    throw 'Pre-condicao nao atendida: Docker indisponivel (o Docker Desktop esta aberto?).'
  }
  Add-Report ('Docker: ' + $dv.Text)
  Add-Report ''

  # -------------------------------------------------------------------------
  Add-Report '############ Preparacao - imagem oficial e conteiner descartavel ############'
  $pull = Invoke-Docker @('pull', $Image)
  Add-Report $pull.Text
  if ($pull.ExitCode -ne 0) { throw 'Falha ao obter a imagem postgres:18.' }
  $digest = Invoke-Docker @('image', 'inspect', '--format', '{{join .RepoDigests ", "}} | Id {{.Id}} | Criada {{.Created}}', $Image)
  Add-Report ('Imagem: ' + $digest.Text)

  $dbPassword = [guid]::NewGuid().ToString('N')
  $runArgs = @(
    'run', '--detach', '--rm',
    '--name', $ContainerName,
    '--label', $Label,
    '--env', ('POSTGRES_PASSWORD=' + $dbPassword),
    '--env', ('POSTGRES_DB=' + $DbName),
    '--mount', ('type=bind,source=' + $ModeloFisico + ',target=/mm/modelo-fisico,readonly'),
    '--mount', ('type=bind,source=' + $SqlDir + ',target=/mm/sql,readonly'),
    $Image
  )
  $run = Invoke-Docker $runArgs
  if ($run.ExitCode -ne 0) { Add-Report $run.Text; throw 'Falha ao criar o conteiner.' }
  $ContainerCreated = $true
  Add-Report ('Conteiner criado: ' + $ContainerName)

  # Aguarda o servidor definitivo. Durante a inicializacao a imagem sobe um
  # servidor temporario que nao escuta TCP; por isso o teste usa 127.0.0.1.
  $ready = $false
  for ($i = 1; $i -le 90; $i++) {
    $probe = Invoke-Docker @('exec', $ContainerName, 'pg_isready', '-h', '127.0.0.1', '-U', 'postgres', '-d', $DbName)
    if ($probe.ExitCode -eq 0) { $ready = $true; break }
    Start-Sleep -Seconds 1
  }
  if (-not $ready) { throw 'O PostgreSQL nao ficou pronto em 90 segundos.' }

  $ver = Invoke-Psql @('-At', '-c', 'select version()')
  $sv  = Invoke-Psql @('-At', '-c', 'show server_version')
  $enc = Invoke-Psql @('-At', '-c', 'show server_encoding')
  $chk = Invoke-Psql @('-At', '-c', 'show data_checksums')
  Add-Report ('PostgreSQL version(): ' + $ver.Text)
  Add-Report ('server_version: ' + $sv.Text + ' | server_encoding: ' + $enc.Text + ' | data_checksums: ' + $chk.Text)
  Add-Criterion 'Versao principal do servidor' '18' (($sv.Text -split '\.')[0])
  Add-Report ''

  # -------------------------------------------------------------------------
  Add-Report '############ ETAPA 1 - DDL em banco vazio (ON_ERROR_STOP=1) ############'
  $e1 = Invoke-Psql @('-v', 'ON_ERROR_STOP=1', '-f', '/mm/modelo-fisico/MM-MOD-008_Modelo_Fisico.sql')
  Add-Report $e1.Text
  Add-Criterion 'ETAPA 1 - codigo de saida do DDL' '0' ([string]$e1.ExitCode)
  Add-Report ''

  Add-Report '############ ETAPA 2 - Reexecucao no mesmo banco (deve falhar: script nao idempotente) ############'
  $e2 = Invoke-Psql @('-v', 'ON_ERROR_STOP=1', '-f', '/mm/modelo-fisico/MM-MOD-008_Modelo_Fisico.sql')
  Add-Report $e2.Text
  Add-Criterion 'ETAPA 2 - codigo de saida da reexecucao' '3' ([string]$e2.ExitCode)
  Add-Criterion 'ETAPA 2 - erro visivel de estrutura existente' 'True' ([string]($e2.Text -match 'relation "account" already exists'))
  Add-Report ''

  Add-Report '############ ETAPA 3 - Conferencia pelo catalogo do PostgreSQL ############'
  $e3 = Invoke-Psql @('-v', 'ON_ERROR_STOP=1', '-P', 'pager=off', '-f', '/mm/sql/consultas_catalogo.sql')
  Add-Report $e3.Text
  Add-Criterion 'ETAPA 3 - codigo de saida das consultas de catalogo' '0' ([string]$e3.ExitCode)
  $e3b = Invoke-Psql @('-v', 'ON_ERROR_STOP=1', '-At', '-f', '/mm/sql/resumo_verificacao.sql')
  Add-Report 'Resumo numerico comparado com o MM-MOD-008:'
  $summary = @{}
  foreach ($line in $e3b.Lines) {
    if ($line -match '^([a-z_]+)=(\d+)$') { $summary[$Matches[1]] = $Matches[2] }
  }
  foreach ($key in $ExpectedSummary.Keys) {
    $got = $(if ($summary.ContainsKey($key)) { $summary[$key] } else { '(ausente)' })
    Add-Criterion ('ETAPA 3 - ' + $key) $ExpectedSummary[$key] $got
  }
  Add-Report ''

  Add-Report '############ ETAPA 4 - 49 testes (11 positivos + 38 negativos) - MM-MOD-008_testes_validacao.sql ############'
  $e4 = Invoke-Psql @('-v', 'ON_ERROR_STOP=1', '-P', 'pager=off', '-f', '/mm/modelo-fisico/MM-MOD-008_testes_validacao.sql')
  Add-Report $e4.Text
  $passed = @($e4.Lines | Where-Object { $_ -match '\|\s*PASSOU\s*$' }).Count
  $failed = @($e4.Lines | Where-Object { $_ -match '\|\s*FALHOU\s*$' }).Count
  Add-Criterion 'ETAPA 4 - codigo de saida dos testes' '0' ([string]$e4.ExitCode)
  Add-Criterion 'ETAPA 4 - testes com PASSOU' '49' ([string]$passed)
  Add-Criterion 'ETAPA 4 - testes com FALHOU' '0' ([string]$failed)
  Add-Criterion 'ETAPA 4 - aviso final "Todos os testes passaram"' 'True' ([string]($e4.Text -match 'Todos os testes passaram'))
  Add-Report ''

  Add-Report '############ ETAPA 5 - Prova: sem o CHECK, a FK composta aceitaria um administrador (transacao desfeita) ############'
  $e5 = Invoke-Psql @('-v', 'ON_ERROR_STOP=1', '-At', '-f', '/mm/sql/prova_check_learner.sql')
  Add-Report $e5.Text
  Add-Criterion 'ETAPA 5 - insercao aceita sem o CHECK' 'True' ([string]($e5.Text -match 'RESULTADO=ACEITA_SEM_CHECK'))
  $e5b = Invoke-Psql @('-At', '-c', "select count(*) from pg_constraint where conname = 'ck_attempt_account_type_learner'")
  Add-Criterion 'ETAPA 5 - CHECK continua existindo apos o ROLLBACK' '1' ($e5b.Text.Trim())
  Add-Report ''

  Add-Report '############ ETAPA 6 - Verificacao do proprio mecanismo de teste ############'
  $e6 = Invoke-Psql @('-v', 'ON_ERROR_STOP=1', '-At', '-f', '/mm/sql/verificacao_harness.sql')
  Add-Report $e6.Text
  Add-Criterion 'ETAPA 6 - S01 (comando aceito indevidamente e detectado)' 'True' ([string]($e6.Text -match 'S01=false;ACEITO'))
  Add-Criterion 'ETAPA 6 - S02 (SQLSTATE divergente e detectado)' 'True' ([string]($e6.Text -match 'S02=false;23514'))
  Add-Report ''

  Add-Report '############ ETAPA 7 - Nenhum dado de teste remanescente ############'
  $e7 = Invoke-Psql @('-v', 'ON_ERROR_STOP=1', '-At', '-f', '/mm/sql/linhas_remanescentes.sql')
  Add-Report $e7.Text
  Add-Criterion 'ETAPA 7 - linhas remanescentes' 'linhas_remanescentes=0' ($e7.Text.Trim())
  Add-Report ''
}
catch {
  Add-Report ''
  Add-Report ('INTERRUPCAO: ' + $_.Exception.Message)
  if (-not $PreconditionFailed) {
    $Criteria.Add([pscustomobject]@{ Criterio = 'Execucao sem interrupcao'; Esperado = 'sem erro'; Obtido = $_.Exception.Message; Resultado = 'FALHOU' })
  }
}
finally {
  # -------------------------------------------------------------------------
  Add-Report '############ Encerramento - remocao do conteiner ############'
  if ($ContainerCreated) {
    $rm = Invoke-Docker @('rm', '--force', $ContainerName)
    Add-Report ('docker rm --force ' + $ContainerName + ' -> codigo ' + $rm.ExitCode)
    $left = Invoke-Docker @('ps', '--all', '--quiet', '--filter', ('name=' + $ContainerName))
    $removed = [string]::IsNullOrWhiteSpace($left.Text)
    Add-Report ('Conteiner removido: ' + $removed)
    $Criteria.Add([pscustomobject]@{ Criterio = 'Conteiner removido'; Esperado = 'True'; Obtido = [string]$removed; Resultado = $(if ($removed) { 'PASSOU' } else { 'FALHOU' }) })
  } else {
    Add-Report 'Nenhum conteiner foi criado.'
  }

  Add-Report ''
  Add-Report '############ RESUMO ############'
  foreach ($c in $Criteria) {
    Add-Report ("[{0}] {1} (esperado: {2} | obtido: {3})" -f $c.Resultado, $c.Criterio, $c.Esperado, $c.Obtido)
  }
  $failedCount = @($Criteria | Where-Object { $_.Resultado -ne 'PASSOU' }).Count
  if ($PreconditionFailed) {
    $final = 'NAO EXECUTADO (pre-condicao nao atendida)'
  } elseif ($failedCount -eq 0 -and $Criteria.Count -gt 0) {
    $final = 'TODOS OS CRITERIOS ATENDIDOS'
  } else {
    $final = "HA $failedCount CRITERIO(S) NAO ATENDIDO(S)"
  }
  Add-Report ''
  Add-Report ('RESULTADO GERAL: ' + $final)
  Add-Report ('Relatorio: ' + $ReportFile)
  Write-ReportFile
  [Console]::OutputEncoding = $OriginalOutputEncoding

  if ($PreconditionFailed) { $code = 2 } elseif ($failedCount -eq 0) { $code = 0 } else { $code = 1 }
  exit $code
}
