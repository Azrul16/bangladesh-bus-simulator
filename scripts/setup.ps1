$ErrorActionPreference = 'Stop'
Set-Location (Join-Path $PSScriptRoot '..')
. "$PSScriptRoot\common.ps1"
New-Item -ItemType Directory -Force .cache, tools, data | Out-Null
$lock = [IO.File]::Open((Join-Path $PWD '.cache\setup.lock'), 'OpenOrCreate', 'ReadWrite', 'None')
try {
    $failures = @()
    foreach ($asset in (Get-Content scripts/assets.json -Raw | ConvertFrom-Json)) {
        try {
            Write-Host "Installing $($asset.name)"
            if ($asset.destination) {
                $marker = Join-Path $asset.destination '.archive-hash'
                $stamp = "$($asset.hash) $($asset.members -join ' ')".Trim()
                if ((Test-Path $marker) -and ((Get-Content $marker) -eq $stamp)) { continue }
                $archive = Receive-File $asset.url ".cache/$($asset.name)" $asset.hash $asset.algorithm
                $stage = Join-Path $PWD ".cache/$($asset.name).stage"
                New-Item -ItemType Directory -Force $stage, $asset.destination | Out-Null
                $members = @($asset.members | Where-Object { $_ })
                & tar.exe -xf $archive -C $stage @members
                if ($LASTEXITCODE) { throw "Archive extraction failed: $archive" }
                $source = if ($asset.subdirectory) { Join-Path $stage $asset.subdirectory } else { $stage }
                Get-ChildItem -LiteralPath $source -Force | Copy-Item -Destination $asset.destination -Recurse -Force
                Set-Content $marker $stamp
                $cache = (Resolve-Path .cache).Path
                $resolvedStage = (Resolve-Path -LiteralPath $stage).Path
                if ($resolvedStage.StartsWith($cache + '\', [StringComparison]::OrdinalIgnoreCase)) {
                    Remove-Item -LiteralPath $resolvedStage -Recurse -Force
                }
            }
        } catch {
            $failures += "$($asset.name): $_"
            Write-Warning $failures[-1]
        }
    }
    foreach ($step in @('configure','python','datasets','optional-tools')) {
        try { & "$PSScriptRoot\$step.ps1" } catch {
            $failures += "${step}: $_"
            Write-Warning $failures[-1]
        }
    }
    if ($failures.Count) { throw ($failures -join [Environment]::NewLine) }
} finally { $lock.Dispose() }
