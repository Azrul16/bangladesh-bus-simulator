function Receive-File($Url, $Path, $Hash, $Algorithm = 'SHA256') {
    if (!$Algorithm) { $Algorithm = 'SHA256' }
    $target = Join-Path $PWD $Path
    if ((Test-Path -LiteralPath $target) -and (!$Hash -or (Get-FileHash -LiteralPath $target -Algorithm $Algorithm).Hash -eq $Hash)) { return $target }
    $partial = "$target.part"
    New-Item -ItemType Directory -Force (Split-Path $target) | Out-Null
    if (!$Hash -or !(Test-Path -LiteralPath $partial) -or (Get-FileHash -LiteralPath $partial -Algorithm $Algorithm).Hash -ne $Hash) {
        $curl = Join-Path $env:SystemRoot 'System32\curl.exe'
        for ($attempt = 1; $attempt -le 4; $attempt++) {
            & $curl --fail --location --silent --show-error --connect-timeout 20 --max-time 1800 --speed-limit 1024 --speed-time 120 --continue-at - --output $partial $Url
            if ($LASTEXITCODE -eq 0) { break }
            if ($LASTEXITCODE -eq 33) {
                Remove-Item -LiteralPath $partial -ErrorAction SilentlyContinue
            }
            if ($attempt -eq 4) { throw "curl exit $LASTEXITCODE for $Url" }
            Start-Sleep -Seconds 2
        }
    }
    if ($Hash -and (Get-FileHash -LiteralPath $partial -Algorithm $Algorithm).Hash -ne $Hash) {
        Remove-Item -LiteralPath $partial
        throw "Checksum mismatch for $Url"
    }
    Move-Item -LiteralPath $partial -Destination $target -Force
    return $target
}
function Set-LocalEnvironment {
    $env:UV_PYTHON_INSTALL_DIR = Join-Path $PWD 'tools\python'
    $env:UV_CACHE_DIR = Join-Path $PWD '.cache\uv'
    $env:UV_PYTHON_DOWNLOADS = 'manual'
    $env:PATH = "$(Join-Path $PWD 'tools\git\cmd');$(Join-Path $PWD 'tools\node');$(Join-Path $PWD 'tools\codex\bin');$env:PATH"
}
