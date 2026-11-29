param(
    [Parameter(Mandatory = $true)][string]$TomcatHome,
    [Parameter(Mandatory = $true)][string]$MariaDbBin,
    [string]$ChromePath = '',
    [string]$OutDir = ''
)

$ErrorActionPreference = 'Stop'
$taskDir = Split-Path -Parent $PSScriptRoot
$root = Split-Path -Parent (Split-Path -Parent $taskDir)
$TomcatHome = (Resolve-Path -LiteralPath $TomcatHome).Path
$MariaDbBin = (Resolve-Path -LiteralPath $MariaDbBin).Path

if ([string]::IsNullOrWhiteSpace($ChromePath)) {
    foreach ($candidate in @(
        (Join-Path ${env:ProgramFiles} 'Google\Chrome\Application\chrome.exe'),
        (Join-Path ${env:ProgramFiles(x86)} 'Google\Chrome\Application\chrome.exe'),
        (Join-Path ${env:ProgramFiles(x86)} 'Microsoft\Edge\Application\msedge.exe'),
        (Join-Path ${env:ProgramFiles} 'Microsoft\Edge\Application\msedge.exe')
    )) {
        if ($candidate -and (Test-Path -LiteralPath $candidate -PathType Leaf)) {
            $ChromePath = $candidate
            break
        }
    }
}
if ([string]::IsNullOrWhiteSpace($ChromePath) -or !(Test-Path -LiteralPath $ChromePath -PathType Leaf)) {
    throw 'Pass -ChromePath pointing to chrome.exe or msedge.exe.'
}

if ([string]::IsNullOrWhiteSpace($OutDir)) {
    $OutDir = Join-Path $taskDir 'screenshots'
} else {
    New-Item -ItemType Directory -Path $OutDir -Force | Out-Null
    $OutDir = (Resolve-Path -LiteralPath $OutDir).Path
}
New-Item -ItemType Directory -Path $OutDir -Force | Out-Null

$java = (Get-Command java.exe -ErrorAction Stop).Source
$node = (Get-Command node.exe -ErrorAction Stop).Source
$mysql = Join-Path $MariaDbBin 'mysql.exe'
$install = Join-Path $MariaDbBin 'mysql_install_db.exe'
$mysqld = Join-Path $MariaDbBin 'mysqld.exe'
$mysqladmin = Join-Path $MariaDbBin 'mysqladmin.exe'
$bootstrap = Join-Path $TomcatHome 'bin\bootstrap.jar'
$war = Join-Path $root 'target\trofinder.war'
foreach ($req in @($mysql, $install, $mysqld, $mysqladmin, $bootstrap, $war)) {
    if (!(Test-Path -LiteralPath $req -PathType Leaf)) { throw "Required binary or artifact missing: $req" }
}

function Test-LoopbackPort([int]$Port) {
    $client = New-Object Net.Sockets.TcpClient
    try { $client.Connect('127.0.0.1', $Port); return $true }
    catch [Net.Sockets.SocketException] { return $false }
    finally { $client.Dispose() }
}

foreach ($port in @(13307, 18082, 19222)) {
    if (Test-LoopbackPort $port) { throw "Isolated port $port is already in use." }
}

$run = Join-Path $root ('runtime\task015-browser\run-' + [Guid]::NewGuid().ToString('N').Substring(0, 8))
$data = Join-Path $run 'mariadb'
$temp = Join-Path $run 'mariadb-temp'
$base = Join-Path $run 'tomcat'
$mediaRoot = Join-Path $run 'media-root'
$configPath = Join-Path $run 'qa-db.properties'
$oldOutputEncoding = $OutputEncoding
$oldConsoleEncoding = [Console]::OutputEncoding
$utf8 = New-Object Text.UTF8Encoding($false)
$OutputEncoding = $utf8
[Console]::OutputEncoding = $utf8

New-Item -ItemType Directory -Path $temp, $mediaRoot -Force | Out-Null
$oldConfig = $env:TROFINDER_DB_CONFIG
$oldMedia = $env:TROFINDER_MEDIA_ROOT
$db = $null
$server = $null

try {
    & $install "--datadir=$data" --port=13307 | Out-Null
    if ($LASTEXITCODE -ne 0) { throw 'MariaDB data init failed.' }

    $db = Start-Process -FilePath $mysqld -ArgumentList @(
        '--no-defaults', "--basedir=""$(Split-Path -Parent $MariaDbBin)""",
        "--datadir=""$data""", "--tmpdir=""$temp""", '--skip-name-resolve',
        '--bind-address=127.0.0.1', '--port=13307', "--log-error=""$run\mariadb.log"""
    ) -PassThru -WindowStyle Hidden

    $mysqlOptions = @('--no-defaults', '--protocol=TCP', '--host=127.0.0.1',
        '--port=13307', '--user=root', '--connect-timeout=2', '--default-character-set=utf8mb4', '--batch')
    $dbReady = $false
    for ($i = 0; $i -lt 120 -and !$db.HasExited; $i++) {
        if (Test-LoopbackPort 13307) {
            try {
                $ans = & $mysql @mysqlOptions --skip-column-names --execute='SELECT 1' 2>$null
                if ($LASTEXITCODE -eq 0 -and $ans -eq '1') { $dbReady = $true; break }
            } catch {}
        }
        Start-Sleep -Milliseconds 250
    }
    if (!$dbReady) {
        $dbLog = Get-Content -Raw -LiteralPath "$run\mariadb.log" -ErrorAction SilentlyContinue
        throw "Isolated MariaDB on 13307 failed to start. Log: $dbLog"
    }

    foreach ($tbl in @('mysql.db', 'mysql.global_priv')) {
        $chk = & $mysql @mysqlOptions --skip-column-names --execute="CHECK TABLE $tbl"
        if (!($chk -match '\sstatus\s+OK$')) {
            & $mysql @mysqlOptions --skip-column-names --execute="REPAIR TABLE $tbl" | Out-Null
        }
    }

    foreach ($sqlFile in @('database\schema.sql', 'database\seed.sql')) {
        Get-Content -Raw -Encoding UTF8 -LiteralPath (Join-Path $root $sqlFile) | & $mysql @mysqlOptions
        if ($LASTEXITCODE -ne 0) { throw "SQL import failed for $sqlFile" }
    }
    Get-Content -Raw -Encoding UTF8 -LiteralPath (Join-Path $root 'qa\TASK-007\fixture.sql') | & $mysql @mysqlOptions trofinder
    if ($LASTEXITCODE -ne 0) { throw 'SQL import failed for TASK-007 fixture.sql' }

    $appPassword = [Guid]::NewGuid().ToString('N')
    $grantSql = @"
CREATE OR REPLACE USER 'trofinder_qa'@'127.0.0.1' IDENTIFIED BY '$appPassword';
GRANT SELECT, INSERT, UPDATE, DELETE ON trofinder.* TO 'trofinder_qa'@'127.0.0.1';
"@
    $grantSql | & $mysql @mysqlOptions
    if ($LASTEXITCODE -ne 0) {
        & $mysql @mysqlOptions --execute='REPAIR TABLE mysql.global_priv, mysql.db; FLUSH PRIVILEGES;' | Out-Null
        $grantSql | & $mysql @mysqlOptions
        if ($LASTEXITCODE -ne 0) { throw 'Failed to create QA DB user.' }
    }

    [IO.File]::WriteAllText($configPath, @"
db.url=jdbc:mariadb://127.0.0.1:13307/trofinder?connectTimeout=3000&socketTimeout=5000
db.user=trofinder_qa
db.password=$appPassword
"@, $utf8)

    $env:TROFINDER_DB_CONFIG = $configPath
    $env:TROFINDER_MEDIA_ROOT = $mediaRoot

    New-Item -ItemType Directory -Path "$base\conf", "$base\logs", "$base\temp", "$base\webapps" -Force | Out-Null
    Copy-Item -Path "$TomcatHome\conf\*" -Destination "$base\conf"
    [IO.File]::WriteAllText("$base\conf\server.xml", @"
<Server port="-1">
    <Service name="Catalina">
        <Connector address="127.0.0.1" port="18082" protocol="HTTP/1.1"
                   URIEncoding="UTF-8" connectionTimeout="10000" />
        <Engine name="Catalina" defaultHost="localhost">
            <Host name="localhost" appBase="webapps" deployOnStartup="true"
                  autoDeploy="false" unpackWARs="true" />
        </Engine>
    </Service>
</Server>
"@, $utf8)
    Copy-Item -LiteralPath $war -Destination "$base\webapps\trofinder.war"

    $server = Start-Process -FilePath $java -ArgumentList @(
        "-Dcatalina.base=""$base""", "-Dcatalina.home=""$TomcatHome""",
        "-Djava.io.tmpdir=""$base\temp""", "-Djava.util.logging.config.file=""$base\conf\logging.properties""",
        '-Djava.util.logging.manager=org.apache.juli.ClassLoaderLogManager',
        '-cp', """$bootstrap;$TomcatHome\bin\tomcat-juli.jar""",
        'org.apache.catalina.startup.Bootstrap', 'start'
    ) -PassThru -WindowStyle Hidden -RedirectStandardOutput "$run\tomcat-stdout.log" -RedirectStandardError "$run\tomcat-stderr.log"

    $webReady = $false
    for ($i = 0; $i -lt 90 -and !$server.HasExited; $i++) {
        if ((Test-Path -LiteralPath "$base\webapps\trofinder\WEB-INF\web.xml") -and (Test-LoopbackPort 18082)) {
            try {
                $resp = Invoke-WebRequest -Uri 'http://127.0.0.1:18082/trofinder/home' -UseBasicParsing -TimeoutSec 2
                if ($resp.StatusCode -eq 0 -or $resp.StatusCode -eq 200) { $webReady = $true; break }
            } catch {}
        }
        Start-Sleep -Milliseconds 250
    }
    if (!$webReady) { throw 'Tomcat on 18082 failed to start.' }

    $env:TF_BASE_URL = 'http://127.0.0.1:18082/trofinder'
    $env:TF_MEDIA_ROOT = $mediaRoot
    $env:TF_RUN_DIR = $run
    $env:TF_DB_PORT = '13307'
    $env:TF_MYSQL_BIN = $mysql
    $env:TF_CHROME_PATH = $ChromePath
    $env:TF_OUT_DIR = $OutDir
    $env:TF_FIXTURE_SCRIPT = (Join-Path $PSScriptRoot 'make-fixtures.ps1')

    & $node (Join-Path $PSScriptRoot 'verify-final-polish.mjs')
    if ($LASTEXITCODE -ne 0) { throw "TASK-015 final polish browser QA failed with exit code $LASTEXITCODE" }

    $tomcatErr = [string](Get-Content -Raw -LiteralPath "$run\tomcat-stderr.log" -ErrorAction SilentlyContinue)
    if ($tomcatErr -match 'SEVERE|LifecycleException|JasperException') {
        throw 'Tomcat logged an unexpected SEVERE/LifecycleException/JasperException during TASK-015 QA.'
    }
    Write-Output 'PASS TASK015-TOMCAT Zero SEVERE/LifecycleException/JasperException'
} finally {
    if ($server -and !$server.HasExited) {
        $server.Kill()
        $server.WaitForExit(5000) | Out-Null
    }
    if ($db -and !$db.HasExited) {
        $shutdown = Start-Process -FilePath $mysqladmin -ArgumentList @(
            '--no-defaults', '--protocol=TCP', '--host=127.0.0.1', '--port=13307', '--user=root', 'shutdown'
        ) -PassThru -WindowStyle Hidden
        if (!$shutdown.WaitForExit(5000)) { $shutdown.Kill() }
        if (!$db.WaitForExit(5000)) {
            $db.Kill()
            $db.WaitForExit(5000) | Out-Null
        }
    }
    $env:TROFINDER_DB_CONFIG = $oldConfig
    $env:TROFINDER_MEDIA_ROOT = $oldMedia
    $OutputEncoding = $oldOutputEncoding
    [Console]::OutputEncoding = $oldConsoleEncoding
    $resolvedRun = (Resolve-Path -LiteralPath $run -ErrorAction SilentlyContinue).Path
    $runParent = (Resolve-Path -LiteralPath (Join-Path $root 'runtime\task015-browser')).Path
    if ($resolvedRun -and (Split-Path -Parent $resolvedRun) -eq $runParent -and (Split-Path -Leaf $resolvedRun) -match '^run-[0-9a-f]{8}$') {
        Remove-Item -LiteralPath $resolvedRun -Recurse -Force -ErrorAction SilentlyContinue
    }
}
