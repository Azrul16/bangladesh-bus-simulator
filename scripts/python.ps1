$ErrorActionPreference = 'Stop'
Set-LocalEnvironment
$uv = 'tools/uv/uv.exe'
& $uv python install 3.12.16 --no-bin
if ($LASTEXITCODE) { throw 'Portable Python installation failed' }
$python = (& $uv python find --managed-python 3.12.16)
if ($LASTEXITCODE) { throw 'Managed Python missing' }
$env:PYTHONNOUSERSITE = '1'
$env:PYTHONPATH = Join-Path $PWD 'tools\python-packages'
& $uv pip sync --python $python --target $env:PYTHONPATH --require-hashes --only-binary :all: scripts/requirements.lock
if ($LASTEXITCODE) { throw 'Python dependency installation failed' }
