param(
    [Parameter(Mandatory = $true)][string]$TomcatHome,
    [Parameter(Mandatory = $true)][string]$MariaDbBin,
    [switch]$ModuleA,
    [switch]$ModuleB,
    [switch]$ModuleC,
    [ValidateSet('outside', 'webroot')][string]$SharedMedia,
    [ValidateSet('deferred', 'enabled')][string]$PublicFavorite
)

$ErrorActionPreference = 'Stop'
if ($SharedMedia -and ($ModuleA -or $ModuleB -or $ModuleC -or $PublicFavorite)) {
    throw 'Run SharedMedia in a separate disposable instance from module regression.'
}
$root = Split-Path -Parent $PSScriptRoot
$TomcatHome = (Resolve-Path -LiteralPath $TomcatHome).Path
$MariaDbBin = (Resolve-Path -LiteralPath $MariaDbBin).Path
$java = (Get-Command java.exe -ErrorAction Stop).Source
$jar = (Get-Command jar.exe -ErrorAction Stop).Source
$mysql = Join-Path $MariaDbBin 'mysql.exe'
$install = Join-Path $MariaDbBin 'mysql_install_db.exe'
$mysqld = Join-Path $MariaDbBin 'mysqld.exe'
$bootstrap = Join-Path $TomcatHome 'bin\bootstrap.jar'
$war = Join-Path $root 'target\trofinder.war'
foreach ($path in @($mysql, $install, $mysqld, $bootstrap, $war)) {
    if (!(Test-Path -LiteralPath $path -PathType Leaf)) { throw "Required file missing at $path" }
}

function Test-LoopbackPort([int]$Port) {
    $client = New-Object Net.Sockets.TcpClient
    try { $client.Connect('127.0.0.1', $Port); return $true }
    catch [Net.Sockets.SocketException] { return $false }
    finally { $client.Dispose() }
}

foreach ($port in @(13306, 18081)) {
    if (Test-LoopbackPort $port) { throw "Test port $port is already occupied." }
}

$entries = & $jar tf $war
if ($LASTEXITCODE -ne 0) { throw 'Cannot read WAR.' }
foreach ($entry in @(
    'WEB-INF/web.xml', 'WEB-INF/classes/vn/trofinder/filter/AuthFilter.class',
    'WEB-INF/classes/vn/trofinder/controller/admin/DashboardServlet.class',
    'WEB-INF/views/public/login.jsp', 'WEB-INF/lib/mariadb-java-client-3.5.3.jar',
    'WEB-INF/lib/jakarta.servlet.jsp.jstl-3.0.1.jar', 'WEB-INF/lib/jakarta.servlet.jsp.jstl-api-3.0.0.jar'
)) {
    if ($entry -notin $entries) { throw "Missing WAR entry $entry" }
}
if ($entries -match '/(jakarta.servlet-api|junit|opentest4j|apiguardian)|db\.properties') {
    throw 'WAR contains a provided dependency, test dependency, or local configuration.'
}
Write-Output 'PASS BUILD-02 WAR structure and dependency scopes'

$run = Join-Path $root ('runtime\task001\run-' + [Guid]::NewGuid().ToString('N').Substring(0, 10))
$data = Join-Path $run 'mariadb'
$temp = Join-Path $run 'mariadb-temp'
$base = Join-Path $run 'tomcat'
$configPath = Join-Path $run 'qa-db.properties'
$oldConfig = $env:TROFINDER_DB_CONFIG
$oldMedia = $env:TROFINDER_MEDIA_ROOT
$oldOutputEncoding = $OutputEncoding
$utf8 = New-Object Text.UTF8Encoding($false)
$OutputEncoding = $utf8
$db = $null
$server = $null

New-Item -ItemType Directory -Path $temp -Force | Out-Null
try {
    & $install "--datadir=$data" --port=13306
    if ($LASTEXITCODE -ne 0) { throw 'MariaDB data initialization failed.' }
    $db = Start-Process -FilePath $mysqld -ArgumentList @(
        '--no-defaults', "--basedir=""$(Split-Path -Parent $MariaDbBin)""",
        "--datadir=""$data""", "--tmpdir=""$temp""", '--skip-name-resolve', '--bind-address=127.0.0.1', '--port=13306',
        "--log-error=""$run\mariadb.log"""
    ) -PassThru -WindowStyle Hidden
    $mysqlOptions = @('--no-defaults', '--protocol=TCP', '--host=127.0.0.1',
        '--port=13306', '--user=root', '--connect-timeout=2', '--default-character-set=utf8mb4', '--batch')
    $dbReady = $false
    for ($retry = 0; $retry -lt 50 -and !$db.HasExited; $retry++) {
        if (Test-LoopbackPort 13306) {
            try {
                $answer = & $mysql @mysqlOptions --skip-column-names --execute='SELECT 1' 2>$null
                if ($LASTEXITCODE -eq 0 -and $answer -eq '1') { $dbReady = $true; break }
            } catch {
                # MariaDB can bind the socket before the handshake is available.
            }
        }
        Start-Sleep -Milliseconds 250
    }
    if (!$dbReady) { throw "Isolated MariaDB failed to listen. See $run\mariadb.log." }

    $initial = & $mysql @mysqlOptions --skip-column-names --execute="SELECT COUNT(*) FROM information_schema.schemata WHERE schema_name='trofinder';"
    if ($LASTEXITCODE -ne 0 -or $initial -ne '0') { throw 'Expected a fresh isolated schema.' }
    # The Windows bootstrap can leave a bad Aria index in the disposable privilege table.
    $grants = & $mysql @mysqlOptions --skip-column-names --execute='CHECK TABLE mysql.db'
    if ($LASTEXITCODE -ne 0) { throw 'Cannot check the isolated MariaDB privilege table.' }
    if (!($grants -match '\sstatus\s+OK$')) {
        $repair = & $mysql @mysqlOptions --skip-column-names --execute='REPAIR TABLE mysql.db'
        if ($LASTEXITCODE -ne 0 -or !($repair -match '\sstatus\s+OK$')) {
            throw 'Could not repair the isolated MariaDB privilege table.'
        }
        Write-Output 'Repaired the Aria privilege index in the disposable MariaDB instance'
    }
    foreach ($sqlFile in @('schema.sql', 'seed.sql', 'seed.sql')) {
        Get-Content -Raw -Encoding UTF8 -LiteralPath (Join-Path $root "database\$sqlFile") | & $mysql @mysqlOptions
        if ($LASTEXITCODE -ne 0) { throw "SQL import failed for $sqlFile." }
    }
    $appPassword = [Guid]::NewGuid().ToString('N')
    @"
CREATE USER 'trofinder_qa'@'127.0.0.1' IDENTIFIED BY '$appPassword';
GRANT SELECT, INSERT, UPDATE, DELETE ON trofinder.* TO 'trofinder_qa'@'127.0.0.1';
"@ | & $mysql @mysqlOptions
    if ($LASTEXITCODE -ne 0) { throw 'Cannot provision the application test account.' }
    Write-Output 'PASS DB-00 Fresh isolated schema imported; seed rerun succeeded'
    $amenityRules = @"
SELECT DELETE_RULE FROM information_schema.REFERENTIAL_CONSTRAINTS
WHERE CONSTRAINT_SCHEMA = 'trofinder' AND TABLE_NAME = 'room_amenities'
    AND REFERENCED_TABLE_NAME = 'amenities'
ORDER BY CONSTRAINT_NAME;
"@
    $roomLinks = @"
SELECT ra.room_id, ra.amenity_id, r.approval_status, r.content_revision
FROM trofinder.room_amenities ra JOIN trofinder.rooms r ON r.id = ra.room_id
ORDER BY ra.room_id, ra.amenity_id;
"@
    $freshRule = & $mysql @mysqlOptions --skip-column-names --execute=$amenityRules
    if ($LASTEXITCODE -ne 0 -or $freshRule -ne 'RESTRICT' -or @($freshRule).Count -ne 1) {
        throw 'Fresh schema must restrict referenced amenity deletion.'
    }
    # Recreate the old FK solely in the disposable instance, then verify the upgrade.
    @"
ALTER TABLE trofinder.room_amenities
    DROP FOREIGN KEY fk_room_amenities_amenity_restrict,
    ADD CONSTRAINT fk_room_amenities_amenity
        FOREIGN KEY (amenity_id) REFERENCES trofinder.amenities (id) ON DELETE CASCADE;
"@ | & $mysql @mysqlOptions
    if ($LASTEXITCODE -ne 0) { throw 'Could not prepare the legacy FK fixture.' }
    $before = @(& $mysql @mysqlOptions --skip-column-names --execute=$roomLinks)
    if ($LASTEXITCODE -ne 0 -or $before.Count -ne 2) { throw 'Legacy fixture must contain two amenity links.' }
    $migration = Join-Path $root 'database\migrations\002_restrict_amenity_delete.sql'
    Get-Content -Raw -Encoding UTF8 -LiteralPath $migration | & $mysql @mysqlOptions
    if ($LASTEXITCODE -ne 0) { throw 'Amenity FK migration failed.' }
    $migratedRule = & $mysql @mysqlOptions --skip-column-names --execute=$amenityRules
    if ($LASTEXITCODE -ne 0 -or $migratedRule -ne 'RESTRICT' -or @($migratedRule).Count -ne 1) {
        throw 'Migration must replace the old FK with a single RESTRICT FK.'
    }
    $after = @(& $mysql @mysqlOptions --skip-column-names --execute=$roomLinks)
    if ($LASTEXITCODE -ne 0 -or ($before -join [Environment]::NewLine) -cne ($after -join [Environment]::NewLine)) {
        throw 'Migration changed existing room links, review states or revisions.'
    }
    Write-Output 'PASS F03-01 Fresh and migrated FK restrict deletion; existing room links and revisions preserved'

    [IO.File]::WriteAllText($configPath, @"
db.url=jdbc:mariadb://127.0.0.1:13306/trofinder?connectTimeout=3000&socketTimeout=5000
db.user=trofinder_qa
db.password=$appPassword
"@, $utf8)
    $env:TROFINDER_DB_CONFIG = $configPath
    $appBase = if ($SharedMedia) { 'qa-deploy' } else { 'webapps' }
    $deploy = Join-Path $base "$appBase\trofinder"
    if ($SharedMedia -eq 'outside' -or $ModuleB -or $ModuleC) {
        $env:TROFINDER_MEDIA_ROOT = Join-Path $run 'media'
    } elseif ($SharedMedia -eq 'webroot') {
        $env:TROFINDER_MEDIA_ROOT = Join-Path $deploy 'media'
    }
    if ($ModuleB -or $ModuleC) {
        New-Item -ItemType Directory -Path $env:TROFINDER_MEDIA_ROOT | Out-Null
    }
    New-Item -ItemType Directory -Path "$base\conf", "$base\logs", "$base\temp", "$base\$appBase" | Out-Null
    Copy-Item -Path "$TomcatHome\conf\*" -Destination "$base\conf"
    [IO.File]::WriteAllText("$base\conf\server.xml", @"
<Server port="-1">
    <Service name="Catalina">
        <Connector address="127.0.0.1" port="18081" protocol="HTTP/1.1"
                   URIEncoding="UTF-8" connectionTimeout="10000" />
        <Engine name="Catalina" defaultHost="localhost">
            <Host name="localhost" appBase="$appBase" deployOnStartup="true"
                  autoDeploy="false" unpackWARs="true" />
        </Engine>
    </Service>
</Server>
"@, $utf8)
    $deployedWar = Join-Path $base "$appBase\trofinder.war"
    Copy-Item -LiteralPath $war -Destination $deployedWar
    if ($PublicFavorite) {
        $probe = Join-Path $run 'favorite-probe'
        $probeClasses = Join-Path $probe 'WEB-INF\classes'
        New-Item -ItemType Directory -Path $probeClasses -Force | Out-Null
        $javac = (Get-Command javac.exe -ErrorAction Stop).Source
        & $javac --release 17 -cp "$root\target\classes;$TomcatHome\lib\servlet-api.jar" -d $probeClasses "$root\qa\TASK-010A\FavoriteViewProbe.java"
        if ($LASTEXITCODE -ne 0) { throw 'Public Favorite QA probe did not compile.' }
        & $jar uf $deployedWar -C $probe WEB-INF/classes
        if ($LASTEXITCODE -ne 0) { throw 'Cannot install the probe in the disposable WAR copy.' }
        if ($PublicFavorite -eq 'enabled') {
            $context = Join-Path $base 'conf\Catalina\localhost'
            New-Item -ItemType Directory -Path $context -Force | Out-Null
            [IO.File]::WriteAllText((Join-Path $context 'trofinder.xml'),
                '<Context><Parameter name="publicFavoriteForms" value="true" override="false"/></Context>', $utf8)
        }
    }
    $startOptions = @{
        FilePath = $java
        ArgumentList = @(
            "-Dcatalina.base=""$base""", "-Dcatalina.home=""$TomcatHome""",
            "-Djava.io.tmpdir=""$base\temp""", "-Djava.util.logging.config.file=""$base\conf\logging.properties""",
            '-Djava.util.logging.manager=org.apache.juli.ClassLoaderLogManager',
            '-cp', """$bootstrap;$TomcatHome\bin\tomcat-juli.jar""",
            'org.apache.catalina.startup.Bootstrap', 'start'
        )
        PassThru = $true
        WindowStyle = 'Hidden'
        RedirectStandardOutput = "$run\tomcat-stdout.log"
        RedirectStandardError = "$run\tomcat-stderr.log"
    }
    $server = Start-Process @startOptions

    $driver = Join-Path $deploy 'WEB-INF\lib\mariadb-java-client-3.5.3.jar'
    $webReady = $false
    for ($retry = 0; $retry -lt 90 -and !$server.HasExited; $retry++) {
        if ((Test-Path -LiteralPath $driver -PathType Leaf) -and (Test-LoopbackPort 18081)) {
            $webReady = $true
            break
        }
        Start-Sleep -Milliseconds 250
    }
    if (!$webReady) { throw "Isolated Tomcat did not prepare the WAR and listener. See $run\tomcat-stderr.log." }

    Write-Output "Runtime logs $run"
    $qaSource = Join-Path $root 'qa\TASK-001\FoundationCheck.java'
    & $java '-Dfile.encoding=UTF-8' -cp "$root\target\classes;$driver" $qaSource 'http://127.0.0.1:18081/trofinder'
    if ($LASTEXITCODE -ne 0) { throw 'Foundation checks failed.' }

    if ($SharedMedia) {
        New-Item -ItemType Directory -Path $env:TROFINDER_MEDIA_ROOT | Out-Null
        $qaSource = Join-Path $root 'qa\TASK-009-F\SharedMediaCheck.java'
        & $java '-Dfile.encoding=UTF-8' '-Djava.awt.headless=true' -cp "$root\target\classes;$driver" $qaSource 'http://127.0.0.1:18081/trofinder' $env:TROFINDER_MEDIA_ROOT $deploy $SharedMedia
        if ($LASTEXITCODE -ne 0) { throw 'Shared Media checks failed.' }
    }

    if ($ModuleA -or $ModuleB -or $PublicFavorite) {
        $fixture = Join-Path $root 'qa\TASK-007\fixture.sql'
        Get-Content -Raw -Encoding UTF8 -LiteralPath $fixture | & $mysql @mysqlOptions trofinder
        if ($LASTEXITCODE -ne 0) { throw 'Module A fixture import failed on the isolated database.' }
        $qaSource = Join-Path $root 'qa\TASK-007\PublicRoomCheck.java'
        & $java '-Dfile.encoding=UTF-8' -cp "$root\target\classes;$driver" $qaSource 'http://127.0.0.1:18081/trofinder'
        if ($LASTEXITCODE -ne 0) { throw 'Module A checks failed.' }
    }

    if ($PublicFavorite) {
        $qaSource = Join-Path $root 'qa\TASK-010A\PublicFavoriteCheck.java'
        & $java '-Dfile.encoding=UTF-8' -cp "$root\target\classes;$driver" $qaSource 'http://127.0.0.1:18081/trofinder' $PublicFavorite
        if ($LASTEXITCODE -ne 0) { throw 'Public Favorite checks failed.' }
    }

    if ($ModuleB) {
        $fixture = Join-Path $root 'qa\TASK-009\fault-fixture.sql'
        Get-Content -Raw -Encoding UTF8 -LiteralPath $fixture | & $mysql @mysqlOptions trofinder
        if ($LASTEXITCODE -ne 0) { throw 'Module B fault fixture import failed on the isolated database.' }
        $qaSource = Join-Path $root 'qa\TASK-009\ModuleBCheck.java'
        & $java '-Dfile.encoding=UTF-8' '-Djava.awt.headless=true' "-Dtrofinder.web.root=$deploy" -cp "$root\target\classes;$driver" $qaSource 'http://127.0.0.1:18081/trofinder' $env:TROFINDER_MEDIA_ROOT "$base\work"
        if ($LASTEXITCODE -ne 0) { throw 'Module B checks failed.' }
        $rootCheck = Join-Path $root 'qa\TASK-009-F\StorageRootCheck.java'
        & $java '-Dfile.encoding=UTF-8' '-Djava.awt.headless=true' -cp "$root\target\classes;$driver" $rootCheck $env:TROFINDER_MEDIA_ROOT $deploy
        if ($LASTEXITCODE -ne 0) { throw 'Storage root checks failed.' }
    }

    if ($ModuleC) {
        $fixture = Join-Path $root 'qa\TASK-012A\fixture.sql'
        Get-Content -Raw -Encoding UTF8 -LiteralPath $fixture | & $mysql @mysqlOptions trofinder
        if ($LASTEXITCODE -ne 0) { throw 'Module C fixture import failed on the isolated database.' }
        $qaSource = Join-Path $root 'qa\TASK-012A\AdminCheck.java'
        & $java '-Dfile.encoding=UTF-8' '-Djava.awt.headless=true' -cp "$root\target\classes;$driver" $qaSource 'http://127.0.0.1:18081/trofinder' $env:TROFINDER_MEDIA_ROOT
        if ($LASTEXITCODE -ne 0) { throw 'Module C checks failed.' }
    }

    $tomcatError = [string](Get-Content -LiteralPath "$run\tomcat-stderr.log" -Raw)
    $tomcatOutput = [string](Get-Content -LiteralPath "$run\tomcat-stdout.log" -Raw)
    $tomcatLog = $tomcatError + $tomcatOutput
    if ($tomcatLog -match 'SEVERE|LifecycleException|JasperException') {
        throw 'Tomcat logged an unexpected runtime or JSP error.'
    }
    if ($tomcatLog -notmatch 'Database operation failed \(SQLException\)') {
        throw 'Missing expected sanitized diagnostic for simulated configuration failure.'
    }
    if ($tomcatLog.Contains($appPassword)) { throw 'Database credential appeared in the runtime log.' }
    Write-Output 'PASS RT-04 Tomcat deployed without unexpected errors; expected database diagnostic was sanitized'
} finally {
    if ($server -and !$server.HasExited) {
        $server.Kill()
        $server.WaitForExit(5000) | Out-Null
    }
    if ($db -and !$db.HasExited) {
        $admin = Join-Path $MariaDbBin 'mysqladmin.exe'
        & $admin --no-defaults --protocol=TCP --host=127.0.0.1 --port=13306 --user=root shutdown
        if (!$db.WaitForExit(5000)) { $db.Kill() }
    }
    $env:TROFINDER_DB_CONFIG = $oldConfig
    $env:TROFINDER_MEDIA_ROOT = $oldMedia
    $OutputEncoding = $oldOutputEncoding
}
