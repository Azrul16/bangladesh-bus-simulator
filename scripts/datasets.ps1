$ErrorActionPreference = 'Stop'
$failures = @()
foreach ($asset in (Get-Content scripts/datasets.json -Raw | ConvertFrom-Json)) {
    try {
        Write-Host "Verifying $($asset.file)"
        $null = Receive-File $asset.url $asset.file $asset.hash $asset.algorithm
    } catch {
        Write-Warning "$($asset.file): $_"
        $failures += $asset.file
    }
}
if ($failures.Count) { throw "Dataset verification failed for $($failures -join ', ')" }
