param(
    [ValidateSet('LocalFirstOfficial','SecurityIntegrity','FunctionalRegression','AndroidNative','LegacyCloud','CommercialReadiness','Integrated')]
    [string]$Suite = 'LocalFirstOfficial',
    [string]$Flutter = 'flutter',
    [switch]$Machine
)
$ErrorActionPreference = 'Stop'
$config = Get-Content -LiteralPath "$PSScriptRoot/manifest.json" -Raw | ConvertFrom-Json -AsHashtable
$root = (Resolve-Path -LiteralPath "$PSScriptRoot/../..").Path
if ($Suite -eq 'Integrated') {
    $paths = @()
} else {
    $selected = $config.suites[$Suite]
    if ($selected.kind -ne 'flutter') {
        $selected | ConvertTo-Json -Depth 5
        return
    }
    $paths = @($selected.paths | Sort-Object -Unique)
}
Push-Location -LiteralPath $root
try {
    foreach ($testPath in $paths) {
        if (!(Test-Path -LiteralPath $testPath -PathType Leaf)) {
            throw "Arquivo de teste ausente: $testPath"
        }
    }
    [string[]]$format = if ($Machine) { @('--reporter','json') } else { @('--reporter','expanded') }
    & $Flutter test --no-pub --concurrency 3 @format @paths
    $code = $LASTEXITCODE
} finally {
    Pop-Location
}
exit $code
