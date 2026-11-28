# Empacota SOMENTE o kit (arquivos versionados) em dist/coding-agent-kit.tar.gz.
# Uso (na raiz do repositório):  powershell -File bootstrap/empacotar-kit.ps1
#
# Usa "git archive", que inclui apenas o que está commitado: dados do projeto
# (tasks/, memory-bank/, inbox/, backups/) nunca entram no pacote.
$ErrorActionPreference = 'Stop'

$raiz = (git rev-parse --show-toplevel).Trim()
Set-Location $raiz

if (git status --porcelain -- coding-agent/coding-agent-kit) {
    Write-Warning 'Há mudanças no kit ainda não commitadas. O pacote leva só o que está no último commit.'
}

New-Item -ItemType Directory -Force dist | Out-Null
$saida = Join-Path $raiz 'dist/coding-agent-kit.tar.gz'
git archive --format=tar.gz --prefix=coding-agent-kit/ -o $saida 'HEAD:coding-agent/coding-agent-kit'
if ($LASTEXITCODE -ne 0) { throw 'git archive falhou (há pelo menos um commit?)' }

$arquivos = (tar tzf $saida | Where-Object { $_ -notmatch '/$' }).Count
$tamanho = [math]::Round((Get-Item $saida).Length / 1KB, 1)
Write-Host "Pacote: $saida ($arquivos arquivos, $tamanho KB)"
Write-Host 'No workspace: arraste o arquivo para o Explorer, depois:'
Write-Host '  cd /projects && tar xzf coding-agent-kit.tar.gz && bash coding-agent-kit/scripts/init-workspace.sh'
