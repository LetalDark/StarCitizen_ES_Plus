<# :
@echo off
setlocal EnableExtensions
title Star Citizen ES Plus - actualizador

REM ============================================================
REM  StarCitizen_ES_Plus_actualizador_v1.0.5.bat   (19-dic-2026)
REM  Traduccion al espanol de Star Citizen (ES Plus):
REM  pone la ultima version de la traduccion y abre el RSI Launcher.
REM
REM  QUE HACE, en este orden:
REM    1. Busca donde tienes instalado Star Citizen (LIVE, PTU y
REM       HOTFIX; pueden estar en discos distintos).
REM    2. Mira cual es la ultima version publicada en
REM       https://github.com/LetalDark/StarCitizen_ES_Plus/releases
REM       y, si no la tienes ya, descarga su zip.
REM    3. Copia el global.ini de cada canal a
REM       <canal>\data\Localization\spanish_(spain)\global.ini
REM       y pone "g_language = spanish_(spain)" en el user.cfg de ese
REM       canal, sin tocar el resto de tus ajustes.
REM    4. Abre el RSI Launcher para que elijas LIVE o PTU (si ya
REM       estaba abierto, lo pone delante).
REM    Crea "RSI Launcher (Traduccion ES Plus)" en el escritorio y en
REM    el menu Inicio, con el icono del launcher, para no tener que
REM    volver a buscar este archivo (si borras uno, vuelve a aparecer
REM    la proxima vez que abras este .bat a mano).
REM
REM  QUE NO HACE: no toca ningun otro archivo del juego, no necesita
REM  administrador y no envia nada tuyo a ningun sitio (solo descarga
REM  de GitHub). Su registro y sus copias de seguridad quedan en
REM  %LOCALAPPDATA%\StarCitizen_ES_Plus\
REM
REM  Volver al ingles: borra la linea g_language del user.cfg.
REM
REM  Historial:
REM    v1.0.0  7-dic-2026  Primera version.
REM    v1.0.1  7-dic-2026  El codigo PowerShell se copia a un .ps1 y se
REM            ejecuta como un script normal, en vez de leerse y
REM            ejecutarse en memoria (Kaspersky lo tomaba por malware).
REM    v1.0.2  7-dic-2026  Se publica dentro de un zip (los navegadores
REM            bloquean descargar un .bat suelto) y se autoactualiza
REM            desde ese zip.
REM    v1.0.3  7-dic-2026  Abierto desde dentro del zip (carpeta temporal)
REM            no se conecta a nada: se copia a su carpeta y se relanza
REM            desde alli. Kaspersky toma por malware cualquier script
REM            que se conecta a internet desde una carpeta temporal.
REM    v1.0.4  13-dic-2026  Con el RSI Launcher ya abierto, lo pone
REM            delante (como el acceso oficial). Abrir este .bat a mano,
REM            sea cual sea la copia, vuelve a crear los accesos que
REM            falten; solo el acceso directo (que pasa --acceso) no
REM            resucita el que hayas borrado. Los accesos apuntan a
REM            cmd.exe (a un .bat Windows no deja anclarlo a la barra
REM            de tareas).
REM    v1.0.5  19-dic-2026  Cada canal recibe la traduccion de SU version
REM            del juego: si tu LIVE ya es una version nueva y la
REM            traduccion de LIVE aun es de la anterior, te pone la de
REM            PTU (o HOTFIX) si es de tu misma version. Cuando el juego
REM            se actualiza, vuelve a mirarlo aunque no haya release nueva.
REM            Y lo primero que hace es ponerse al dia el mismo: si hay un
REM            actualizador nuevo, lo pone y arranca ya el nuevo, que es
REM            el que pone la traduccion y abre el launcher (hasta la
REM            v1.0.4 el nuevo no se usaba hasta la vez siguiente).
REM ============================================================

set "ESPLUS_ACT_VER=1.0.5"
set "ESPLUS_ACT_BAT=%~f0"
set "ESPLUS_ACT_ACCESO="
if /i "%~1"=="--acceso" set "ESPLUS_ACT_ACCESO=1"
set "ESPLUS_ACT_DIR=%LOCALAPPDATA%\StarCitizen_ES_Plus"
if defined ESPLUS_ACT_CASA set "ESPLUS_ACT_DIR=%ESPLUS_ACT_CASA%"
if not exist "%ESPLUS_ACT_DIR%\" mkdir "%ESPLUS_ACT_DIR%"
REM Abierto desde dentro de un zip, Windows lo ejecuta desde una carpeta
REM temporal. Desde ahi no se conecta a nada: se copia a su carpeta (sin
REM la marca de "descargado") y se relanza desde alli con el Explorador.
set "ESPLUS_ACT_AQUI=%~dp0"
set "ESPLUS_ACT_ENTEMP="
set "ESPLUS_ACT_SINTEMP=%ESPLUS_ACT_AQUI:\AppData\Local\Temp\=%"
if /i not "%ESPLUS_ACT_SINTEMP%"=="%ESPLUS_ACT_AQUI%" set "ESPLUS_ACT_ENTEMP=1"
call set "ESPLUS_ACT_SINTEMP=%%ESPLUS_ACT_AQUI:%TEMP%\=%%"
if /i not "%ESPLUS_ACT_SINTEMP%"=="%ESPLUS_ACT_AQUI%" set "ESPLUS_ACT_ENTEMP=1"
if defined ESPLUS_ACT_PRUEBA set "ESPLUS_ACT_ENTEMP="
if defined ESPLUS_ACT_ENTEMP (
    type "%~f0" > "%ESPLUS_ACT_DIR%\desde_zip.bat"
    start "" "%WINDIR%\explorer.exe" "%ESPLUS_ACT_DIR%\desde_zip.bat"
    exit /b
)
REM Este mismo archivo es tambien un script de PowerShell valido (todo lo
REM de arriba es un comentario para PowerShell): se copia tal cual a un
REM .ps1 y se ejecuta como cualquier script.
type "%~f0" > "%ESPLUS_ACT_DIR%\actualizador.ps1"
REM Lanzar y salir en UNA linea: cmd la lee entera antes de ejecutarla, asi
REM que este .bat se puede sustituir por una version nueva mientras corre.
powershell -NoProfile -ExecutionPolicy RemoteSigned -File "%ESPLUS_ACT_DIR%\actualizador.ps1" & exit /b
#>

# ------------------------------------------------------------------
# A partir de aqui es PowerShell (el .bat de arriba lo copia a un .ps1 y lo arranca).
# ------------------------------------------------------------------
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
$Ver = $env:ESPLUS_ACT_VER
$Repo = 'LetalDark/StarCitizen_ES_Plus'
$Canales = @('LIVE', 'PTU', 'HOTFIX')
$Prueba = [bool]$env:ESPLUS_ACT_PRUEBA   # pruebas: sin launcher, sin preguntas, sin pausa
$Casa = if ($env:ESPLUS_ACT_CASA) { $env:ESPLUS_ACT_CASA } else { Join-Path $env:LOCALAPPDATA 'StarCitizen_ES_Plus' }
[void][IO.Directory]::CreateDirectory($Casa)
$LogF = Join-Path $Casa 'actualizador.log'
$EstF = Join-Path $Casa 'estado.json'
$RaicesF = Join-Path $Casa 'carpetas_juego.txt'
$CopiaBat = Join-Path $Casa 'StarCitizen_ES_Plus_actualizador.bat'
$script:Avisos = 0
$Utf8SinBom = New-Object Text.UTF8Encoding $false

# --- registro -------------------------------------------------------
if ((Test-Path -LiteralPath $LogF) -and (Get-Item -LiteralPath $LogF).Length -gt 256KB) {
    $ult = Get-Content -LiteralPath $LogF -Tail 400
    [IO.File]::WriteAllLines($LogF, $ult, $Utf8SinBom)
}
function Log($m) {
    $l = '{0:yyyy-MM-dd HH:mm:ss}  {1}' -f (Get-Date), $m
    try { [IO.File]::AppendAllText($LogF, $l + "`r`n", $Utf8SinBom) } catch {}
}
function Di($m) { Write-Host "     $m" -ForegroundColor Gray; Log $m }
function Ok($m) { Write-Host '   [OK] ' -ForegroundColor Green -NoNewline; Write-Host $m; Log "OK $m" }
function Aviso($m) { $script:Avisos++; Write-Host '   [ ! ] ' -ForegroundColor Yellow -NoNewline; Write-Host $m -ForegroundColor Yellow; Log "AVISO $m" }
$script:NPaso = 0
function Paso($t) {
    $script:NPaso++
    Write-Host ''
    Write-Host "  $($script:NPaso). " -ForegroundColor Cyan -NoNewline
    Write-Host $t.ToUpper() -ForegroundColor White
    Write-Host ('  ' + ([string][char]0x2500) * 58) -ForegroundColor DarkGray
}
function Cabecera {
    $ancho = 58; $b = [string][char]0x2550; $v = [string][char]0x2551
    Write-Host ''
    Write-Host ('  ' + [char]0x2554 + $b * $ancho + [char]0x2557) -ForegroundColor Cyan
    foreach ($f in @(@('', 'Gray'), @('STAR CITIZEN  ES PLUS', 'White'), @("Traduccion al espanol  -  Actualizador v$Ver", 'Gray'), @('', 'Gray'))) {
        Write-Host ('  ' + $v) -ForegroundColor Cyan -NoNewline
        Write-Host ('    ' + $f[0]).PadRight($ancho) -ForegroundColor $f[1] -NoNewline
        Write-Host $v -ForegroundColor Cyan
    }
    Write-Host ('  ' + [char]0x255A + $b * $ancho + [char]0x255D) -ForegroundColor Cyan
}

function Leer-Compartido($f) {
    # El launcher puede tener su log abierto: leer sin bloquearlo.
    $fs = New-Object IO.FileStream($f, [IO.FileMode]::Open, [IO.FileAccess]::Read, [IO.FileShare]::ReadWrite)
    try { (New-Object IO.StreamReader($fs)).ReadToEnd() } finally { $fs.Dispose() }
}
function Sha($f) { (Get-FileHash -LiteralPath $f -Algorithm SHA256).Hash }

# --- 1. donde esta el juego ----------------------------------------
function Es-Canal($raiz, $ch) {
    if (-not $raiz) { return $false }
    $d = Join-Path $raiz $ch
    (Test-Path -LiteralPath (Join-Path $d 'build_manifest.id')) -or
    (Test-Path -LiteralPath (Join-Path $d 'Bin64\StarCitizen.exe'))
}

function Raices-Candidatas {
    $c = New-Object System.Collections.Generic.List[string]
    if ($env:ESPLUS_ACT_RAIZ) { $c.Add($env:ESPLUS_ACT_RAIZ); return , $c }
    if (Test-Path -LiteralPath $RaicesF) {
        foreach ($l in [IO.File]::ReadAllLines($RaicesF)) { if ($l.Trim()) { $c.Add($l.Trim()) } }
    }
    # El log del launcher dice donde instalo cada canal (el ultimo manda).
    $logs = @('rsilauncher\logs\log.old.log', 'rsilauncher\logs\log.log', 'rsilauncher\log.log')
    foreach ($rel in $logs) {
        $f = Join-Path $env:APPDATA $rel
        if (-not (Test-Path -LiteralPath $f)) { continue }
        try { $t = Leer-Compartido $f } catch { continue }
        foreach ($m in [regex]::Matches($t, 'Installing Star Citizen \S+ \S+ at ([A-Za-z]:.+?) \(type:')) {
            $c.Insert(0, ($m.Groups[1].Value -replace '\\\\', '\'))
        }
    }
    # Sitios habituales en cada disco fijo.
    foreach ($d in [IO.DriveInfo]::GetDrives()) {
        if ($d.DriveType -ne 'Fixed' -or -not $d.IsReady) { continue }
        $r = $d.RootDirectory.FullName
        foreach ($s in 'Program Files\Roberts Space Industries\StarCitizen', 'Roberts Space Industries\StarCitizen',
            'StarCitizen', 'Games\Roberts Space Industries\StarCitizen', 'Games\StarCitizen') {
            $c.Add((Join-Path $r $s))
        }
    }
    return , $c
}

function Pedir-Carpeta {
    Add-Type -AssemblyName System.Windows.Forms
    $dlg = New-Object System.Windows.Forms.FolderBrowserDialog
    $dlg.Description = 'No se ha encontrado Star Citizen. Selecciona la carpeta StarCitizen (la que contiene LIVE o PTU).'
    $dlg.ShowNewFolderButton = $false
    $dueno = New-Object System.Windows.Forms.Form -Property @{ TopMost = $true }
    try { if ($dlg.ShowDialog($dueno) -ne 'OK') { return $null } } finally { $dueno.Dispose() }
    $p = $dlg.SelectedPath
    if ($Canales -contains (Split-Path $p -Leaf).ToUpper()) { $p = Split-Path $p -Parent }
    return $p
}

function Buscar-Instalacion {
    $inst = [ordered]@{}
    $cands = Raices-Candidatas
    foreach ($ch in $Canales) {
        foreach ($r in $cands) { if (Es-Canal $r $ch) { $inst[$ch] = $r; break } }
    }
    if ($inst.Count -eq 0 -and -not $Prueba -and -not $env:ESPLUS_ACT_RAIZ) {
        $p = Pedir-Carpeta
        if ($p) { foreach ($ch in $Canales) { if (Es-Canal $p $ch) { $inst[$ch] = $p } } }
    }
    if ($inst.Count -gt 0 -and -not $env:ESPLUS_ACT_RAIZ) {
        $todas = @($inst.Values) + @(if (Test-Path -LiteralPath $RaicesF) { [IO.File]::ReadAllLines($RaicesF) })
        [IO.File]::WriteAllLines($RaicesF, [string[]]@($todas | Where-Object { $_ } | Select-Object -Unique), $Utf8SinBom)
    }
    return $inst
}

# --- 2. ultima version publicada -----------------------------------
function Ultima-Release {
    if ($env:ESPLUS_ACT_ZIP) {
        return @{ tag = 'local'; zip = $env:ESPLUS_ACT_ZIP; local = $true }
    }
    [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
    $h = @{ 'User-Agent' = 'StarCitizen-ES-Plus-actualizador'; 'Accept' = 'application/vnd.github+json' }
    try {
        if ($env:ESPLUS_ACT_SIN_API) { throw 'prueba: sin API' }
        $api = if ($env:ESPLUS_ACT_API) { $env:ESPLUS_ACT_API } else { "https://api.github.com/repos/$Repo/releases/latest" }   # pruebas: release simulada
        $rel = Invoke-RestMethod -Uri $api -Headers $h -TimeoutSec 30
    } catch {
        # Plan B sin la API (limite de 60 consultas/hora por IP, compartido por
        # todo un clan detras del mismo router): releases/latest redirige a
        # la etiqueta de la ultima version y el zip se llama igual que ella.
        Log "API de GitHub sin respuesta ($($_.Exception.Message)): plan B"
        $r = Invoke-WebRequest -Uri "https://github.com/$Repo/releases/latest" -Headers @{ 'User-Agent' = $h['User-Agent'] } -UseBasicParsing -TimeoutSec 30
        $tag = $r.BaseResponse.ResponseUri.AbsoluteUri.TrimEnd('/').Split('/')[-1]
        if ($tag -notmatch '^v\d+\.\d+\.\d+$') { throw "no se ha podido leer la ultima version ($tag)" }
        return @{ tag = $tag; url = "https://github.com/$Repo/releases/download/$tag/StarCitizen_ES_Plus_$tag.zip"; size = $null; digest = $null; local = $false; act = $null }
    }
    $a = @($rel.assets | Where-Object { $_.name -match '^StarCitizen_ES_Plus_v\d+\.\d+\.\d+\.zip$' }) | Select-Object -First 1
    if (-not $a) { throw "la ultima version ($($rel.tag_name)) no incluye el paquete de traduccion" }
    $act = $null
    foreach ($b in @($rel.assets)) {
        if ($b.name -match '^StarCitizen_ES_Plus_actualizador_v(\d+\.\d+\.\d+)\.zip$') {
            $act = @{ ver = $Matches[1]; url = $b.browser_download_url; digest = $b.digest }
        }
    }
    return @{ tag = $rel.tag_name; url = $a.browser_download_url; size = [long]$a.size; digest = $a.digest; local = $false; act = $act }
}

function Actualizar-Actualizador($act) {
    # Solo desde una version PUBLICADA (nunca desde el codigo en curso del
    # repo) y solo si su huella SHA-256 coincide con la que da GitHub.
    if (-not $act -or [version]$act.ver -le [version]$Ver) { return }
    if (-not (Test-Path -LiteralPath $CopiaBat)) {
        Di "Nueva version del actualizador disponible (v$($act.ver)): https://github.com/$Repo/releases/latest"
        return
    }
    if ($act.digest -notmatch '^sha256:([0-9a-fA-F]{64})$') { Log "actualizador v$($act.ver) sin huella publicada: no lo pongo"; return }
    $quiero = $Matches[1].ToUpper()
    $zip = Join-Path $Casa 'actualizador_nuevo.zip'
    $tmp = "$CopiaBat.nuevo"
    try {
        Invoke-WebRequest -Uri $act.url -OutFile $zip -Headers @{ 'User-Agent' = 'StarCitizen-ES-Plus-actualizador' } -UseBasicParsing -TimeoutSec 60
        if ((Sha $zip) -ne $quiero) { throw 'la huella SHA-256 no coincide' }
        Add-Type -AssemblyName System.IO.Compression.FileSystem
        $z = [IO.Compression.ZipFile]::OpenRead($zip)
        try {
            $e = @($z.Entries | Where-Object { $_.Name -eq "StarCitizen_ES_Plus_actualizador_v$($act.ver).bat" })
            if ($e.Count -ne 1) { throw 'el paquete no contiene el actualizador' }
            [IO.Compression.ZipFileExtensions]::ExtractToFile($e[0], $tmp, $true)
        } finally { $z.Dispose() }
        $t = [IO.File]::ReadAllText($tmp)
        if (-not $t.StartsWith('<# :') -or -not $t.Contains('set "ESPLUS_ACT_VER=' + $act.ver + '"')) { throw 'el archivo descargado no es un actualizador valido' }
        Move-Item -LiteralPath $tmp -Destination $CopiaBat -Force
        Ok "Actualizador actualizado: v$Ver -> v$($act.ver)"
    } catch {
        Remove-Item -LiteralPath $tmp -Force -ErrorAction SilentlyContinue
        Log "no pude poner el actualizador v$($act.ver): $($_.Exception.Message)"
    } finally {
        Remove-Item -LiteralPath $zip -Force -ErrorAction SilentlyContinue
    }
}

function Descargar($rel) {
    if ($rel.local) { return $rel.zip }
    $dest = Join-Path $Casa 'descarga.zip'
    $h = @{ 'User-Agent' = 'StarCitizen-ES-Plus-actualizador' }
    Invoke-WebRequest -Uri $rel.url -OutFile $dest -Headers $h -UseBasicParsing -TimeoutSec 300
    $len = (Get-Item -LiteralPath $dest).Length
    if ($null -ne $rel.size -and $len -ne $rel.size) { throw "descarga incompleta ($len de $($rel.size) bytes)" }
    if ($rel.digest -match '^sha256:([0-9a-fA-F]{64})$' -and (Sha $dest) -ne $Matches[1].ToUpper()) {
        throw 'la descarga no coincide con la huella SHA-256 publicada en GitHub'
    }
    return $dest
}

function Ini-Problema($p) {
    # Antes de sustituir nada se comprueba que el archivo nuevo esta entero.
    $b = [IO.File]::ReadAllBytes($p)
    if ($b.Length -lt 5MB) { return "demasiado pequeno ($($b.Length) bytes)" }
    if (-not ($b[0] -eq 0xEF -and $b[1] -eq 0xBB -and $b[2] -eq 0xBF)) { return 'no es UTF-8 con BOM' }
    $n = [regex]::Matches([Text.Encoding]::UTF8.GetString($b), '(?m)^[^;\r\n=][^=\r\n]*=').Count
    if ($n -lt 50000) { return "solo tiene $n textos" }
    return $null
}

function Sacar-Inis($zip) {
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $out = [ordered]@{}
    $z = [IO.Compression.ZipFile]::OpenRead($zip)
    try {
        foreach ($e in $z.Entries) {
            $n = $e.FullName -replace '\\', '/'
            if ($n -match '^(LIVE|PTU|HOTFIX)/data/Localization/spanish_\(spain\)/global\.ini$') {
                $ch = $Matches[1]
                $dst = Join-Path $Casa "nuevo_$ch.ini"
                [IO.Compression.ZipFileExtensions]::ExtractToFile($e, $dst, $true)
                $prob = Ini-Problema $dst
                if ($prob) { Aviso "La traduccion de $ch del paquete esta danada ($prob): se omite"; continue }
                $out[$ch] = $dst
            }
        }
    } finally { $z.Dispose() }
    return $out
}

# --- 2b. que traduccion va a cada canal ------------------------------
function Juego-Instalado($raiz, $ch) {
    # Version (X.Y) y build del juego instalado en ese canal, o $null.
    try {
        $f = Join-Path (Join-Path $raiz $ch) 'build_manifest.id'
        if (-not (Test-Path -LiteralPath $f)) { return $null }
        $d = (Get-Content -LiteralPath $f -Raw | ConvertFrom-Json).Data
        $v = if ("$($d.Branch)" -match '(\d+)\.(\d+)') { "$($Matches[1]).$($Matches[2])" } else { $null }
        return @{ ver = $v; build = "$($d.RequestedP4ChangeNum)" }
    } catch { Log "no pude leer la version de $ch : $($_.Exception.Message)"; return $null }
}

function Version-Ini($f) {
    # La traduccion dice su version en Frontend_PU_Version ("Alpha 5.0: ...").
    $m = [regex]::Match([IO.File]::ReadAllText($f), '(?m)^Frontend_PU_Version(?:,P)?=Alpha (\d+)\.(\d+)')
    if ($m.Success) { return "$($m.Groups[1].Value).$($m.Groups[2].Value)" }
    return $null
}

function Elegir-Ini($ch, $inis, $verIni, $juego) {
    # La del propio canal si es de su version (o si no se sabe); si no, la de
    # otro canal del zip que si lo sea (LIVE recien salida: la del PTU).
    $propio = if ($inis.Contains($ch)) { $ch } else { $null }
    if (-not $juego -or -not $juego.ver) { return $propio }
    if ($propio -and (-not $verIni[$propio] -or $verIni[$propio] -eq $juego.ver)) { return $propio }
    foreach ($c in 'PTU', 'HOTFIX', 'LIVE') {
        if ($c -ne $ch -and $inis.Contains($c) -and $verIni[$c] -eq $juego.ver) { return $c }
    }
    return $propio
}

# --- 3. poner la traduccion ----------------------------------------
function Ajustar-UserCfg($dirCanal, $ch) {
    $f = Join-Path $dirCanal 'user.cfg'
    $lin = @(); if (Test-Path -LiteralPath $f) { $lin = @([IO.File]::ReadAllLines($f)) }
    $hayLang = $false; $hayAudio = $false
    $nuevo = @(foreach ($l in $lin) {
            if ($l -match '^\s*g_language\s*=') { $hayLang = $true; 'g_language = spanish_(spain)' }
            else { if ($l -match '^\s*g_languageAudio\s*=') { $hayAudio = $true }; $l }
        })
    if (-not $hayLang) { $nuevo += 'g_language = spanish_(spain)' }
    if (-not $hayAudio) { $nuevo += 'g_languageAudio=english' }
    if (($nuevo -join "`n") -eq ($lin -join "`n")) { return }
    if ((Test-Path -LiteralPath $f) -and -not (Test-Path -LiteralPath (Join-Path $Casa "user_cfg_original_$ch.cfg"))) {
        Copy-Item -LiteralPath $f -Destination (Join-Path $Casa "user_cfg_original_$ch.cfg")
    }
    [IO.File]::WriteAllText($f, (($nuevo -join "`r`n") + "`r`n"), $Utf8SinBom)
    Di "$ch : idioma configurado en espanol (user.cfg)"
}

function Poner-Traduccion($ch, $raiz, $ini) {
    $dirCanal = Join-Path $raiz $ch
    $dirLoc = Join-Path $dirCanal 'data\Localization\spanish_(spain)'
    $dest = Join-Path $dirLoc 'global.ini'
    try {
        [void][IO.Directory]::CreateDirectory($dirLoc)
        if ((Test-Path -LiteralPath $dest) -and (Sha $dest) -eq (Sha $ini)) {
            Ok "$ch : traduccion al dia ($dirCanal)"
        } else {
            if (Test-Path -LiteralPath $dest) { Copy-Item -LiteralPath $dest -Destination (Join-Path $Casa "anterior_$ch.ini") -Force }
            $tmp = "$dest.nuevo"
            Copy-Item -LiteralPath $ini -Destination $tmp -Force
            Move-Item -LiteralPath $tmp -Destination $dest -Force
            Ok "$ch : traduccion actualizada ($dirCanal)"
        }
        Ajustar-UserCfg $dirCanal $ch
        return (Sha $dest)
    } catch [UnauthorizedAccessException] {
        Aviso "$ch : sin permiso de escritura en $dirCanal. Cierra esta ventana y ejecuta el actualizador como administrador (clic derecho > Ejecutar como administrador)."
    } catch [IO.IOException] {
        Aviso "$ch : no se puede escribir en $dirCanal. Cierra el juego y vuelve a intentarlo. Detalle: $($_.Exception.Message)"
    } catch {
        Aviso "$ch : error al instalar la traduccion en $dirCanal. Detalle: $($_.Exception.Message)"
    }
    return $null
}

# --- 4. el launcher y el acceso directo ----------------------------
function Buscar-Launcher {
    $c = New-Object System.Collections.Generic.List[string]
    foreach ($k in 'HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*',
        'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*',
        'HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*') {
        try {
            foreach ($p in @(Get-ItemProperty $k -ErrorAction SilentlyContinue | Where-Object { $_.DisplayName -like 'RSI Launcher*' })) {
                if ($p.InstallLocation) { $c.Add((Join-Path $p.InstallLocation 'RSI Launcher.exe')) }
                if ($p.DisplayIcon) { $c.Add((Join-Path (Split-Path (($p.DisplayIcon -replace '"', '') -replace ',\d+$', '') -Parent) 'RSI Launcher.exe')) }
            }
        } catch {}
    }
    $c.Add((Join-Path $env:ProgramFiles 'Roberts Space Industries\RSI Launcher\RSI Launcher.exe'))
    return ($c | Where-Object { $_ -and (Test-Path -LiteralPath $_) } | Select-Object -First 1)
}

function Rutas-Accesos {
    if ($env:ESPLUS_ACT_ACCESOS) {   # pruebas: carpetas falsas en vez de las del usuario
        return @{ Escritorio = (Join-Path $env:ESPLUS_ACT_ACCESOS 'Escritorio'); Inicio = (Join-Path $env:ESPLUS_ACT_ACCESOS 'Inicio') }
    }
    return @{ Escritorio = [Environment]::GetFolderPath('Desktop'); Inicio = [Environment]::GetFolderPath('Programs') }
}

function Accesos-Directos($exe) {
    # 1. Este .bat se copia a %LOCALAPPDATA% (nombre fijo) para que los accesos
    #    no dependan de la carpeta de Descargas. Nunca se baja de version.
    $yo = $env:ESPLUS_ACT_BAT
    if ($yo -ne $CopiaBat) {
        $verCopia = $null
        if (Test-Path -LiteralPath $CopiaBat) {
            if ([IO.File]::ReadAllText($CopiaBat) -match 'set "ESPLUS_ACT_VER=(\d+\.\d+\.\d+)"') { $verCopia = $Matches[1] }
        }
        if (-not $verCopia -or ([version]$Ver -ge [version]$verCopia -and (Sha $yo) -ne (Sha $CopiaBat))) {
            Copy-Item -LiteralPath $yo -Destination $CopiaBat -Force
            if ($verCopia) { Di "Accesos directos actualizados (v$Ver)" }
        }
    }
    if ($Prueba -and -not $env:ESPLUS_ACT_ACCESOS) { return }
    # 2. "RSI Launcher (Traduccion ES Plus)" en el escritorio y en el menu
    #    Inicio, con el icono del RSI Launcher: al buscar "rsi" sale debajo
    #    del oficial. Abrir el .bat a mano (cualquier copia, tambien la de
    #    %LOCALAPPDATA%) = instalar: crea los que falten. Los accesos pasan
    #    --acceso y desde ellos no se resucita el que hayas borrado.
    #    (v1.0.3 decidia por la ruta del .bat: abrir la copia instalada a
    #    mano no reponia el acceso borrado.)
    $nombre = 'RSI Launcher (Traducci' + [char]0xF3 + 'n ES Plus).lnk'
    $rutas = Rutas-Accesos
    $flag = Join-Path $Casa 'accesos_creados.txt'
    $desdeAcceso = [bool]$env:ESPLUS_ACT_ACCESO
    $primera = (-not $desdeAcceso) -or -not (Test-Path -LiteralPath $flag)
    Log "abierto desde $(if ($desdeAcceso) { 'un acceso directo' } else { 'el .bat a mano' }): $yo"
    # Apuntan a cmd.exe con el .bat de argumento: Windows no deja anclar a la
    # barra de tareas un acceso que apunta a un .bat, y a un .exe si.
    $cmd = Join-Path $env:WINDIR 'System32\cmd.exe'
    $args_ = '/c ""' + $CopiaBat + '" --acceso"'
    $ws = New-Object -ComObject WScript.Shell
    $creados = 0
    foreach ($dir in $rutas.Escritorio, $rutas.Inicio) {
        if (-not $dir) { continue }
        $ruta = Join-Path $dir $nombre
        $existe = Test-Path -LiteralPath $ruta
        if (-not $existe -and -not $primera) { Log "acceso borrado, no lo repongo (abierto desde un acceso): $ruta"; continue }
        [void][IO.Directory]::CreateDirectory($dir)
        $lnk = $ws.CreateShortcut($ruta)
        $icono = if ($exe) { "$exe,0" } else { '' }
        if ($existe -and $lnk.TargetPath -eq $cmd -and $lnk.Arguments -eq $args_ -and $lnk.IconLocation -eq $icono) { continue }
        Log "$(if ($existe) { 'acceso puesto al dia' } else { 'acceso creado' }): $ruta"
        $lnk.TargetPath = $cmd
        $lnk.Arguments = $args_
        $lnk.WorkingDirectory = $Casa
        $lnk.Description = 'Instala la ultima traduccion al espanol y abre el RSI Launcher'
        if ($icono) { $lnk.IconLocation = $icono }
        $lnk.Save()
        $creados++
    }
    if (-not (Test-Path -LiteralPath $flag)) { [IO.File]::WriteAllText($flag, (Get-Date -Format s), $Utf8SinBom) }
    if ($creados) { Ok "Acceso directo ""$($nombre -replace '\.lnk$','')"" creado en el escritorio y en el menu Inicio" }
}

function Traer-Launcher($exe) {
    # 1. Como el acceso oficial: abrir el exe otra vez avisa al que ya corre
    #    (solo admite una copia) y este saca su ventana, aunque estuviera
    #    minimizado o en la bandeja. Por el Explorador, como al abrirlo.
    if ($exe) { Start-Process -FilePath (Join-Path $env:WINDIR 'explorer.exe') -ArgumentList ('"' + $exe + '"') }
    # 2. Por si Windows no le deja ponerse delante: activar su ventana desde
    #    aqui (esta ventana es la que tiene el foco: la acabas de abrir).
    $ws = New-Object -ComObject WScript.Shell
    for ($i = 1; $i -le 10; $i++) {
        Start-Sleep -Milliseconds 500
        $p = @(Get-Process -Name 'RSI Launcher' -ErrorAction SilentlyContinue | Where-Object { $_.MainWindowHandle -ne 0 -and $_.MainWindowTitle -notlike '*Overlay*' }) | Select-Object -First 1
        if (-not $p) { continue }
        $ok = $ws.AppActivate($p.Id)
        Log "launcher delante: ventana visible al intento $i, AppActivate=$ok"
        return
    }
    Log 'launcher delante: su ventana no aparecio en 5 s (queda lo que haga el paso 1)'
}

# --- programa --------------------------------------------------------
try { $Host.UI.RawUI.WindowTitle = "Star Citizen ES Plus - Actualizador v$Ver" } catch {}
if ($env:ESPLUS_ACT_RELANZADO -and -not $Prueba) { Clear-Host }
Cabecera
Log "---- actualizador v$Ver$(if ($env:ESPLUS_ACT_RELANZADO) { ' (relanzado tras ponerse al dia)' })"

# Lo primero, el propio actualizador: si hay uno nuevo publicado, se pone,
# esta ventana deja de hacer nada y lo hace todo el nuevo (traduccion y
# launcher). Asi la traduccion la pone siempre la ultima version.
Paso 'Comprobando actualizaciones'
$exe = Buscar-Launcher
try { Accesos-Directos $exe } catch { Aviso "No se han podido crear los accesos directos. Detalle: $($_.Exception.Message)" }
$rel = $null; $relErr = $null
try { $rel = Ultima-Release } catch { $relErr = $_.Exception.Message }
if ($rel -and $rel.act) { Actualizar-Actualizador $rel.act }
$verCopia = $null
if ((Test-Path -LiteralPath $CopiaBat) -and [IO.File]::ReadAllText($CopiaBat) -match 'set "ESPLUS_ACT_VER=(\d+\.\d+\.\d+)"') { $verCopia = $Matches[1] }
if ($verCopia -and [version]$verCopia -gt [version]$Ver) {
    if ($env:ESPLUS_ACT_RELANZADO) {
        Log "ya relanzado una vez y la copia (v$verCopia) sigue siendo mas nueva que yo (v$Ver): sigo yo"
    } else {
        Di "Iniciando la nueva version del actualizador (v$verCopia)..."
        $env:ESPLUS_ACT_RELANZADO = '1'
        $arg = if ($env:ESPLUS_ACT_ACCESO) { ' --acceso' } else { '' }
        Start-Process -FilePath (Join-Path $env:WINDIR 'System32\cmd.exe') -ArgumentList ('/c ""' + $CopiaBat + '"' + $arg + '"') -NoNewWindow -Wait
        exit
    }
}
if ($rel) { Ok "Actualizador al dia (v$Ver)" }

try {
    Paso 'Instalaciones de Star Citizen'
    $inst = Buscar-Instalacion
    if ($inst.Count -eq 0) {
        Aviso 'No se ha encontrado ninguna instalacion de Star Citizen. La traduccion no se ha instalado.'
    } else {
        $juegos = @{}
        foreach ($ch in $inst.Keys) {
            $juegos[$ch] = Juego-Instalado $inst[$ch] $ch
            $jv = if ($juegos[$ch]) { " (version $($juegos[$ch].ver), build $($juegos[$ch].build))" } else { '' }
            Di "$ch detectado en $($inst[$ch])$jv"
        }
        $est = $null
        if (Test-Path -LiteralPath $EstF) { try { $est = Get-Content -LiteralPath $EstF -Raw | ConvertFrom-Json } catch {} }
        if ($relErr) {
            Aviso "No se ha podido consultar la ultima version. Comprueba la conexion a internet. Detalle: $relErr"
            Aviso 'Se mantiene la traduccion instalada.'
        }
        if ($rel) {
            Paso 'Traduccion'
            Di "Ultima version publicada: $($rel.tag)"
            # Ya al dia = misma version y los archivos instalados intactos.
            $alDia = $false
            if ($est -and $est.tag -eq $rel.tag -and -not $rel.local) {
                $alDia = $true
                foreach ($ch in $inst.Keys) {
                    # El juego se actualizo desde la ultima vez (o el estado es
                    # de la v1.0.4, que no lo guardaba): volver a elegir.
                    if ($juegos[$ch] -and "$($juegos[$ch].build)" -ne "$($est.builds.$ch)") {
                        Log "$ch : build del juego $($juegos[$ch].build), la ultima vez $($est.builds.$ch): vuelvo a mirar"
                        $alDia = $false; break
                    }
                    if (@($est.en_release) -notcontains $ch) { continue }
                    $f = Join-Path $inst[$ch] "$ch\data\Localization\spanish_(spain)\global.ini"
                    if (-not (Test-Path -LiteralPath $f) -or (Sha $f) -ne $est.instalados.$ch) { $alDia = $false }
                    else { Ajustar-UserCfg (Join-Path $inst[$ch] $ch) $ch }
                }
            }
            if ($alDia) {
                Ok "La traduccion ya esta actualizada ($($rel.tag))"
            } else {
                Di 'Descargando la traduccion...'
                $zip = Descargar $rel
                $inis = Sacar-Inis $zip
                $verIni = @{}
                foreach ($c in @($inis.Keys)) { $verIni[$c] = Version-Ini $inis[$c]; Log "traduccion $c del zip: version $($verIni[$c])" }
                $hechos = @{}; $builds = @{}
                foreach ($ch in $inst.Keys) {
                    if ($juegos[$ch]) { $builds[$ch] = $juegos[$ch].build }
                    $src = Elegir-Ini $ch $inis $verIni $juegos[$ch]
                    if (-not $src) { Di "$ch : esta version no incluye traduccion para $ch; sin cambios"; continue }
                    if ($src -ne $ch) {
                        Di "$ch : el juego esta en la version $($juegos[$ch].ver) y aun no hay traduccion de $ch para ella; se instala la de $src (misma version)"
                    } elseif ($juegos[$ch] -and $juegos[$ch].ver -and $verIni[$ch] -and $verIni[$ch] -ne $juegos[$ch].ver) {
                        Di "$ch : el juego esta en la version $($juegos[$ch].ver) y la traduccion disponible es de la $($verIni[$ch]); se actualizara automaticamente cuando se publique la nueva"
                    }
                    $h = Poner-Traduccion $ch $inst[$ch] $inis[$src]
                    if ($h) { $hechos[$ch] = $h }
                }
                if ($script:Avisos -eq 0) {
                    $nuevoEst = @{ tag = $rel.tag; en_release = @($hechos.Keys); instalados = $hechos; builds = $builds; fecha = (Get-Date -Format s) }
                    [IO.File]::WriteAllText($EstF, ($nuevoEst | ConvertTo-Json), $Utf8SinBom)
                }
                foreach ($f in Get-ChildItem -LiteralPath $Casa -Filter 'nuevo_*.ini') { Remove-Item -LiteralPath $f.FullName -Force }
                if (-not $rel.local) { Remove-Item -LiteralPath (Join-Path $Casa 'descarga.zip') -Force -ErrorAction SilentlyContinue }
            }
        }
    }
} catch {
    Aviso "Error inesperado: $($_.Exception.Message)"
    Aviso 'Se mantiene la traduccion instalada.'
}

Paso 'RSI Launcher'
if ($Prueba) {
    Di 'Modo prueba: el RSI Launcher no se abre'
} elseif (Get-Process -Name 'RSI Launcher' -ErrorAction SilentlyContinue) {
    Di 'El RSI Launcher ya esta abierto: se muestra en primer plano.'
    try { Traer-Launcher $exe } catch { Log "no pude poner delante el launcher: $($_.Exception.Message)" }
} elseif ($exe) {
    Di 'Abriendo el RSI Launcher...'
    # A traves del Explorador: lanzado desde aqui se engancharia a esta
    # ventana, escribiria en ella y Windows lo cerraria al cerrarse esta.
    Start-Process -FilePath (Join-Path $env:WINDIR 'explorer.exe') -ArgumentList ('"' + $exe + '"')
} else {
    Aviso 'No se ha encontrado el RSI Launcher: abrelo manualmente.'
}

Write-Host ''
Write-Host ('  ' + ([string][char]0x2550) * 60) -ForegroundColor Cyan
if ($script:Avisos -gt 0) {
    Write-Host "  Finalizado con $($script:Avisos) aviso(s). Registro: $LogF" -ForegroundColor Yellow
    if (-not $Prueba) { [void](Read-Host '  Pulsa Intro para cerrar') }
} else {
    Write-Host '  Proceso completado correctamente.' -ForegroundColor Green
    if (-not $Prueba) {
        Write-Host '  Esta ventana se cerrara automaticamente.' -ForegroundColor DarkGray
        Start-Sleep -Seconds 4
    }
}
