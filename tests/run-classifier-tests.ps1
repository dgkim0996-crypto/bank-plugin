$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$app = Join-Path $root 'bin\BankMode.exe'
$csc = Join-Path $env:WINDIR 'Microsoft.NET\Framework64\v4.0.30319\csc.exe'
if (-not (Test-Path $app)) { throw "앱 빌드가 필요합니다: $app" }
if (-not (Test-Path $csc)) { throw "C# 컴파일러를 찾을 수 없습니다: $csc" }

$temp = Join-Path ([IO.Path]::GetTempPath()) ("bankmode-tests-" + [Guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $temp | Out-Null
try {
    Copy-Item -LiteralPath $app -Destination $temp
    foreach ($name in 'ClassifierTests', 'OperationResultTests') {
        $testExe = Join-Path $temp "$name.exe"
        & $csc /nologo /target:exe /codepage:65001 "/r:$app" /r:System.Core.dll "/out:$testExe" (Join-Path $PSScriptRoot "$name.cs")
        if ($LASTEXITCODE -ne 0) { throw "$name 컴파일 실패 (exit $LASTEXITCODE)" }
        & $testExe
        if ($LASTEXITCODE -ne 0) { throw "$name 실패 (exit $LASTEXITCODE)" }
    }
}
finally {
    Remove-Item -LiteralPath $temp -Recurse -Force -ErrorAction SilentlyContinue
}
