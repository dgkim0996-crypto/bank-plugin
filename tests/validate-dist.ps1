$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$dist = Join-Path $root 'dist'
$manifestPath = Join-Path $root 'chrome-extension\manifest.json'
$catalogPath = Join-Path $root 'chrome-extension\sites.json'
$zipPath = Join-Path $dist 'bankmode-extension-store-v*.zip'

$manifest = Get-Content -LiteralPath $manifestPath -Raw -Encoding UTF8 | ConvertFrom-Json
$sites = @((Get-Content -LiteralPath $catalogPath -Raw -Encoding UTF8 | ConvertFrom-Json))
if (-not $manifest.version -or $manifest.version -notmatch '^\d+\.\d+\.\d+$') { throw 'manifest.version 형식이 올바르지 않습니다.' }
if (@($manifest.host_permissions | Where-Object { $_ -eq '*://*/*' -or $_ -eq 'http://*/*' -or $_ -eq 'https://*/*' }).Count -gt 0) {
    throw '모든 사이트에 대한 필수 host permission이 포함되어 있습니다.'
}

$hosts = foreach ($site in $sites) {
    $uri = $null
    if (-not [Uri]::TryCreate($site.url, [UriKind]::Absolute, [ref]$uri) -or $uri.Scheme -ne 'https' -or [string]::IsNullOrWhiteSpace($site.name)) {
        throw "사이트 카탈로그 항목이 올바르지 않습니다: $($site | ConvertTo-Json -Compress)"
    }
    '*://*.' + ($uri.Host -replace '^www\.', '') + '/*'
}
$expectedPermissions = @($hosts | Sort-Object -Unique)
$actualPermissions = @($manifest.host_permissions | Sort-Object -Unique)
if (($expectedPermissions -join "`n") -cne ($actualPermissions -join "`n")) {
    throw "manifest.host_permissions가 sites.json과 다릅니다.`n기대: $($expectedPermissions -join ', ')`n실제: $($actualPermissions -join ', ')"
}

$installers = @(Get-Item (Join-Path $dist 'BankMode-Setup.exe') -ErrorAction SilentlyContinue)
$zips = @(Get-ChildItem $dist -Filter 'bankmode-extension-store-v*.zip' -File)
if ($installers.Count -ne 1) { throw '설치 프로그램이 하나 있어야 합니다.' }
if ($zips.Count -ne 1 -or $zips[0].Name -ne "bankmode-extension-store-v$($manifest.version).zip") { throw '현재 버전과 일치하는 스토어 ZIP이 정확히 하나 있어야 합니다.' }

Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem
$archive = [IO.Compression.ZipFile]::OpenRead($zips[0].FullName)
try {
    $entries = @($archive.Entries)
    $names = @($entries | ForEach-Object FullName)
    foreach ($required in 'manifest.json', 'background.js', 'common.js', 'popup.html', 'popup.js', 'popup.css', 'sites.json', 'icons/icon16.png', 'icons/icon32.png', 'icons/icon48.png', 'icons/icon128.png') {
        if ($names -cnotcontains $required) { throw "ZIP에 필수 파일이 없습니다: $required" }
    }
    if (@($names | Where-Object { $_.Contains('\') -or $_.StartsWith('/') -or $_ -match '(^|/)\.\.?(/|$)' }).Count -gt 0) {
        throw 'ZIP에 안전하지 않은 경로가 있습니다.'
    }
    if (@($names | Group-Object | Where-Object Count -gt 1).Count -gt 0) { throw 'ZIP에 중복 경로가 있습니다.' }
    $entry = $archive.GetEntry('manifest.json')
    $reader = [IO.StreamReader]::new($entry.Open())
    try { $packaged = $reader.ReadToEnd() | ConvertFrom-Json }
    finally { $reader.Dispose() }
    if ($packaged.version -ne $manifest.version) { throw 'ZIP 안 manifest의 버전이 저장소와 다릅니다.' }
    if ($packaged.PSObject.Properties.Name -contains 'key') { throw 'ZIP 안 manifest에 개발 키가 남아 있습니다.' }
    $packagedPermissions = @($packaged.host_permissions | Sort-Object -Unique)
    if (($packagedPermissions -join "`n") -cne ($expectedPermissions -join "`n")) {
        throw 'ZIP 안 필수 host permissions가 사이트 카탈로그와 다릅니다.'
    }
}
finally { $archive.Dispose() }

Write-Host "배포 패키지 검사 통과: v$($manifest.version), 사이트 $($sites.Count)개, 파일 $($entries.Count)개" -ForegroundColor Green
