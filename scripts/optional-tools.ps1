$ErrorActionPreference = 'Stop'
Set-LocalEnvironment
foreach ($tool in (Get-Content scripts/optional-tools.json -Raw | ConvertFrom-Json)) {
    if (Get-Command $tool.command -ErrorAction SilentlyContinue) { continue }
    $filename = if ($tool.archive) { $tool.archive } else { "$($tool.name).zip" }
    $archive = Receive-File $tool.url ".cache/$filename" $tool.hash
    $target = Join-Path $PWD "tools/$($tool.name)"
    New-Item -ItemType Directory -Force $target | Out-Null
    $tarArgs = @($tool.tarArgs | Where-Object { $_ })
    & tar.exe -xf $archive -C $target @tarArgs
    if ($LASTEXITCODE) { throw "Failed to extract $($tool.name)" }
    & $tool.command --version
    if ($LASTEXITCODE) { throw "$($tool.command) failed to start" }
}
