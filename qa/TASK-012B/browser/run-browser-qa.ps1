param(
    [Parameter(Mandatory = $true)][string]$TomcatHome,
    [Parameter(Mandatory = $true)][string]$MariaDbBin,
    [string]$ChromePath = '',
    [string]$OutDir = '',
    [ValidateSet('browser', 'integration', 'before-fixes', 'delivery')][string]$Suite = 'browser',
    [string]$WarPath = ''
)

$ErrorActionPreference = 'Stop'
$taskDir = Split-Path -Parent $PSScriptRoot
$root = Split-Path -Parent (Split-Path -Parent $taskDir)
$TomcatHome = (Resolve-Path -LiteralPath $TomcatHome).Path
$MariaDbBin = (Resolve-Path -LiteralPath $MariaDbBin).Path

if ($Suite -eq 'browser' -and [string]::IsNullOrWhiteSpace($ChromePath)) {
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
if ($Suite -eq 'browser' -and ([string]::IsNullOrWhiteSpace($ChromePath) -or !(Test-Path -LiteralPath $ChromePath -PathType Leaf))) {
    throw 'Pass -ChromePath pointing to chrome.exe or msedge.exe.'
}

if ([string]::IsNullOrWhiteSpace($OutDir)) {
    $OutDir = Join-Path $root 'runtime\task012b-browser\screenshots'
} else {
    New-Item -ItemType Directory -Path $OutDir -Force | Out-Null
    $OutDir = (Resolve-Path -LiteralPath $OutDir).Path
}

$java = (Get-Command java.exe -ErrorAction Stop).Source
$node = (Get-Command node.exe -ErrorAction Stop).Source
$mysql = Join-Path $MariaDbBin 'mysql.exe'
$install = Join-Path $MariaDbBin 'mysql_install_db.exe'
$mysqld = Join-Path $MariaDbBin 'mysqld.exe'
$mysqladmin = Join-Path $MariaDbBin 'mysqladmin.exe'
$bootstrap = Join-Path $TomcatHome 'bin\bootstrap.jar'
$war = if ($WarPath) { (Resolve-Path -LiteralPath $WarPath).Path } else { Join-Path $root 'target\trofinder.war' }
foreach ($req in @($mysql, $install, $mysqld, $mysqladmin, $bootstrap, $war)) {
    if (!(Test-Path -LiteralPath $req -PathType Leaf)) { throw "Required binary or artifact missing: $req" }
}

function Test-LoopbackPort([int]$Port) {
    $client = New-Object Net.Sockets.TcpClient
    try { $client.Connect('127.0.0.1', $Port); return $true }
    catch [Net.Sockets.SocketException] { return $false }
    finally { $client.Dispose() }
}

$ports = if ($Suite -eq 'browser') { @(13307, 18082, 19222) } else { @(13307, 18082) }
foreach ($port in $ports) {
    if (Test-LoopbackPort $port) { throw "Isolated port $port is already in use." }
}

$run = Join-Path $root ('runtime\task012b-browser\run-' + [Guid]::NewGuid().ToString('N').Substring(0, 8))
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
    for ($i = 0; $i -lt 60 -and !$db.HasExited; $i++) {
        if (Test-LoopbackPort 13307) {
            try {
                $ans = & $mysql @mysqlOptions --skip-column-names --execute='SELECT 1' 2>$null
                if ($LASTEXITCODE -eq 0 -and $ans -eq '1') { $dbReady = $true; break }
            } catch {}
        }
        Start-Sleep -Milliseconds 250
    }
    if (!$dbReady) { throw "Isolated MariaDB on 13307 failed to start. See $run\mariadb.log." }

    $chk = & $mysql @mysqlOptions --skip-column-names --execute='CHECK TABLE mysql.db'
    if (!($chk -match '\sstatus\s+OK$')) {
        & $mysql @mysqlOptions --skip-column-names --execute='REPAIR TABLE mysql.db' | Out-Null
    }

    function Invoke-MysqlFile([string]$FilePath, [string]$Database = '') {
        $tmpErr = Join-Path $run 'mysql-err.log'
        $argList = $mysqlOptions + $(if ($Database) { @($Database) } else { @() })
        $p = Start-Process -FilePath $mysql -ArgumentList $argList -RedirectStandardInput $FilePath -RedirectStandardError $tmpErr -WindowStyle Hidden -PassThru
        $null = $p.Handle
        if (!$p.WaitForExit(12000)) {
            $p.Kill()
            $p.WaitForExit(5000) | Out-Null
            throw "SQL import timed out for $([IO.Path]::GetFileName($FilePath)) in the disposable database."
        }
        if ($p.ExitCode -ne 0) {
            $errMsg = Get-Content -Raw -LiteralPath $tmpErr -ErrorAction SilentlyContinue
            throw "SQL import failed for $([IO.Path]::GetFileName($FilePath)) (exit $($p.ExitCode)): $errMsg"
        }
    }

    if ($Suite -eq 'delivery') {
        $schemas = & $mysql @mysqlOptions --skip-column-names --execute="SELECT COUNT(*) FROM information_schema.schemata WHERE schema_name='trofinder';"
        if ($LASTEXITCODE -ne 0 -or $schemas -ne '0') { throw 'Expected a fresh disposable delivery database.' }
    }
    foreach ($sqlFile in @('database\schema.sql', 'database\seed.sql')) {
        Invoke-MysqlFile (Join-Path $root $sqlFile)
    }
    if ($Suite -eq 'delivery') {
        Write-Output 'PASS RC-01 Fresh isolated database imported packaged schema and seed only; media root started empty'
    } else {
        Invoke-MysqlFile (Join-Path $root 'qa\TASK-012A\fixture.sql') 'trofinder'

        $cover1 = ([Guid]::NewGuid().ToString('D').ToLowerInvariant()) + '.jpg'
        $photo2 = ([Guid]::NewGuid().ToString('D').ToLowerInvariant()) + '.png'
        $cover3 = ([Guid]::NewGuid().ToString('D').ToLowerInvariant()) + '.jpg'
        & (Join-Path $PSScriptRoot 'make-fixtures.ps1') -MediaRoot $mediaRoot -Cover1 $cover1 -Photo2 $photo2 -Cover3 $cover3
        if ($LASTEXITCODE -ne 0) { throw 'Fixture image creation failed.' }

        $imgSqlFile = Join-Path $run 'attach-images.sql'
    [IO.File]::WriteAllText($imgSqlFile, @"
INSERT INTO room_images (room_id, file_name, is_cover, sort_order)
SELECT id, '$cover1', 1, 0 FROM rooms WHERE title = 'QA012 Room 7';
INSERT INTO room_images (room_id, file_name, is_cover, sort_order)
SELECT id, '$photo2', 0, 1 FROM rooms WHERE title = 'QA012 Room 7';
INSERT INTO room_images (room_id, file_name, is_cover, sort_order)
SELECT id, '$cover3', 1, 0 FROM rooms WHERE title = 'QA012 Room 6';
"@, $utf8)
        Invoke-MysqlFile $imgSqlFile 'trofinder'
    }

    $appPassword = [Guid]::NewGuid().ToString('N')
    $userSqlFile = Join-Path $run 'create-user.sql'
    [IO.File]::WriteAllText($userSqlFile, @"
CREATE OR REPLACE USER 'trofinder_qa'@'127.0.0.1' IDENTIFIED BY '$appPassword';
GRANT SELECT, INSERT, UPDATE, DELETE ON trofinder.* TO 'trofinder_qa'@'127.0.0.1';
"@, $utf8)
    $repairSqlFile = Join-Path $run 'repair-priv.sql'
    [IO.File]::WriteAllText($repairSqlFile, "REPAIR TABLE mysql.global_priv, mysql.db;`nFLUSH PRIVILEGES;`n", $utf8)
    try {
        Invoke-MysqlFile $userSqlFile
    } catch {
        Invoke-MysqlFile $repairSqlFile
        Invoke-MysqlFile $userSqlFile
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
                if ($resp.StatusCode -eq 200) { $webReady = $true; break }
            } catch {}
        }
        Start-Sleep -Milliseconds 250
    }
    if (!$webReady) { throw "Tomcat on 18082 failed to start. See $run\tomcat-stderr.log." }

    $env:TF_BASE_URL = 'http://127.0.0.1:18082/trofinder'
    $env:TF_MEDIA_ROOT = $mediaRoot
    $env:TF_RUN_DIR = $run
    $env:TF_DB_PORT = '13307'
    $env:TF_MYSQL_BIN = $mysql
    $env:TF_CHROME_PATH = $ChromePath
    $env:TF_OUT_DIR = $OutDir

    if ($Suite -eq 'browser') {
        & $node (Join-Path $PSScriptRoot 'verify-e2e.mjs')
    } elseif ($Suite -eq 'delivery') {
        & $node (Join-Path $root 'qa\TASK-016\verify-delivery.mjs')
    } else {
        & $node (Join-Path $root 'qa\TASK-013\verify-integration.mjs') $Suite
    }
    if ($LASTEXITCODE -ne 0) { throw "QA suite $Suite failed with exit code $LASTEXITCODE" }

    $tomcatErr = [string](Get-Content -Raw -LiteralPath "$run\tomcat-stderr.log" -ErrorAction SilentlyContinue)
    if ($tomcatErr -match 'SEVERE|LifecycleException|JasperException' -or $tomcatErr.Contains($appPassword)) {
        throw 'Tomcat logged an unexpected SEVERE/LifecycleException/JasperException during Admin browser QA.'
    }
    if ($Suite -eq 'browser') {
        Write-Output 'PASS ADMIN-BROWSER-QA-TOMCAT Zero SEVERE/LifecycleException/JasperException'
    } elseif ($Suite -eq 'delivery') {
        Write-Output 'PASS RC-07 Tomcat deployed the selected WAR with no unexpected servlet/JSP diagnostics'
    } else {
        Write-Output 'PASS INTEGRATION-TOMCAT Zero SEVERE/LifecycleException/JasperException'
    }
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
    $runParent = (Resolve-Path -LiteralPath (Join-Path $root 'runtime\task012b-browser')).Path
    if ($resolvedRun -and (Split-Path -Parent $resolvedRun) -eq $runParent -and (Split-Path -Leaf $resolvedRun) -match '^run-[0-9a-f]{8}$') {
        Remove-Item -LiteralPath $resolvedRun -Recurse -Force -ErrorAction SilentlyContinue
    }
}
