# Installs or updates WoWtation Hints in the World of Warcraft Forever client.
#   irm https://raw.githubusercontent.com/aelder/wowtation-hints-releases/main/update.ps1 | iex
# Send your recorded fights (/wowhint record) to the developer:
#   & ([scriptblock]::Create((irm https://raw.githubusercontent.com/aelder/wowtation-hints-releases/main/update.ps1))) -Send -Note 'what happened'
# With a folder the script cannot find:
#   & ([scriptblock]::Create((irm https://raw.githubusercontent.com/aelder/wowtation-hints-releases/main/update.ps1))) -AddOns 'D:\Games\World of Warcraft\_forever_\Interface\AddOns'
param([string]$AddOns, [string]$Zip, [switch]$Send, [string]$Note)
$ErrorActionPreference = 'Stop'
$Url = 'https://github.com/aelder/wowtation-hints-releases/releases/latest/download/WoWtationHints.zip'
$Upload = 'https://wowtation-recordings.aelder.workers.dev/upload'
$Ours = '^WoWtation(Hints[A-Za-z]+|ControllerPreset)$'
$Home_ = if ($env:LOCALAPPDATA) { $env:LOCALAPPDATA } else { $HOME }
$Saved = Join-Path $Home_ 'WoWtationHints\addons-path.txt'
$SentLog = Join-Path $Home_ 'WoWtationHints\sent.txt'

# Sends each character's recording file once. Only the file's contents go:
# never its folder path, which holds the account number and character name.
function Send-Recordings([string]$AddOns, [string]$Note) {
    $forever = Split-Path (Split-Path $AddOns -Parent) -Parent
    $files = @(Get-ChildItem -Path (Join-Path $forever 'WTF\Account\*\*\*\SavedVariables\WoWtationHintsPanel.lua') -ErrorAction SilentlyContinue |
        Where-Object { Select-String -Path $_.FullName -Pattern '\["lines"\] = \{' -Quiet })
    if (-not $files) {
        Write-Host "No recordings found. In game, type /wowhint record, fight, then /reload or log out to save them."
        return
    }
    $sent = @{}
    if (Test-Path $SentLog) { Get-Content $SentLog | ForEach-Object { $sent[$_] = $true } }
    $build = ''
    $toc = Join-Path $AddOns 'WoWtationHintsPanel\WoWtationHintsPanel.toc'
    if (Test-Path $toc) { $build = (Select-String -Path $toc -Pattern '^## Version: (.+)$').Matches[0].Groups[1].Value.Trim() }
    $note = ($Note -replace "[^\w .,:;!?'()\-+/#]", '')
    if ($note.Length -gt 300) { $note = $note.Substring(0, 300) }
    [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
    $count = 0
    foreach ($file in $files) {
        $bytes = [IO.File]::ReadAllBytes($file.FullName)
        $hash = (Get-FileHash -Path $file.FullName -Algorithm SHA256).Hash.ToLower()
        if ($sent[$hash]) { continue }
        $buffer = New-Object IO.MemoryStream
        $gzip = New-Object IO.Compression.GZipStream($buffer, [IO.Compression.CompressionMode]::Compress)
        $gzip.Write($bytes, 0, $bytes.Length)
        $gzip.Close()
        $headers = @{ 'X-WoWtation-Build' = $build; 'X-WoWtation-Note' = $note }
        try {
            Invoke-WebRequest -Uri $Upload -Method Post -Body $buffer.ToArray() -ContentType 'application/gzip' -Headers $headers -UseBasicParsing | Out-Null
        } catch {
            Write-Host "Sending failed: $($_.Exception.Message)"
            return
        }
        Add-Content -Path $SentLog -Value $hash
        $count++
    }
    if ($count) { Write-Host "Sent $count recording file(s). Thank you!" }
    else { Write-Host "Those recordings were already sent. Record new fights with /wowhint record." }
    Write-Host "To free space for new recordings, type /wowhint record clear in game."
}

function Find-Forever {
    $roots = @()
    foreach ($key in 'HKLM:\SOFTWARE\WOW6432Node\Blizzard Entertainment\World of Warcraft',
                     'HKLM:\SOFTWARE\Blizzard Entertainment\World of Warcraft') {
        $p = (Get-ItemProperty -Path $key -Name InstallPath -ErrorAction SilentlyContinue).InstallPath
        if ($p) { $roots += Split-Path $p.TrimEnd('\', '/') -Parent }
    }
    if (${env:ProgramFiles(x86)}) { $roots += Join-Path ${env:ProgramFiles(x86)} 'World of Warcraft' }
    if ($env:ProgramFiles) { $roots += Join-Path $env:ProgramFiles 'World of Warcraft' }
    foreach ($drive in (Get-PSDrive -PSProvider FileSystem -ErrorAction SilentlyContinue).Root) {
        foreach ($sub in 'World of Warcraft', 'Games\World of Warcraft', 'Program Files (x86)\World of Warcraft') {
            $roots += Join-Path $drive $sub
        }
    }
    foreach ($root in $roots | Select-Object -Unique) {
        $forever = Join-Path $root '_forever_'
        if (Test-Path $forever) { return Join-Path $forever 'Interface\AddOns' }
    }
}

if (-not $AddOns -and (Test-Path $Saved)) { $AddOns = (Get-Content $Saved -Raw).Trim() }
if (-not $AddOns) { $AddOns = Find-Forever }
if (-not $AddOns) {
    Write-Host "Could not find the Forever client (a '_forever_' folder inside 'World of Warcraft')."
    Write-Host "Run the script again with -AddOns '<World of Warcraft>\_forever_\Interface\AddOns'."
    return
}
if ((Split-Path (Split-Path $AddOns -Parent) -Parent | Split-Path -Leaf) -ne '_forever_') {
    Write-Host "$AddOns is not the Forever client's Interface\AddOns folder."
    return
}
New-Item -ItemType Directory -Force -Path $AddOns | Out-Null
New-Item -ItemType Directory -Force -Path (Split-Path $Saved -Parent) | Out-Null
Set-Content -Path $Saved -Value $AddOns
if ($Send) { Send-Recordings $AddOns $Note; return }

$work = Join-Path ([IO.Path]::GetTempPath()) ("wowtation-" + [Guid]::NewGuid())
New-Item -ItemType Directory -Path $work | Out-Null
try {
    if (-not $Zip) {
        [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
        $Zip = Join-Path $work 'WoWtationHints.zip'
        Write-Host "Downloading the latest build..."
        Invoke-WebRequest -Uri $Url -OutFile $Zip -UseBasicParsing
    }
    $unpacked = Join-Path $work 'unpacked'
    Expand-Archive -Path $Zip -DestinationPath $unpacked
    $folders = Get-ChildItem -Path $unpacked -Force
    if (-not $folders -or ($folders | Where-Object { -not $_.PSIsContainer -or $_.Name -notmatch $Ours })) {
        throw "The download does not look like a WoWtation Hints build. Nothing was changed."
    }
    # Replace every WoWtation Hints folder, including class packs a newer build dropped.
    Get-ChildItem -Path $AddOns -Directory | Where-Object { $_.Name -match $Ours } | Remove-Item -Recurse -Force
    foreach ($folder in $folders) { Move-Item -Path $folder.FullName -Destination (Join-Path $AddOns $folder.Name) }
    $version = (Select-String -Path (Join-Path $AddOns 'WoWtationHintsPanel\WoWtationHintsPanel.toc') -Pattern '^## Version: (.+)$').Matches[0].Groups[1].Value
    Write-Host "Installed WoWtation Hints $version in $AddOns"
    Write-Host "If the game is running, type /reload (restart it after a first install)."
} finally {
    Remove-Item -Recurse -Force $work -ErrorAction SilentlyContinue
}
