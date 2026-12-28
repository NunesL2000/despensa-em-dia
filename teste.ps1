$ErrorActionPreference='Stop'
$dir=Join-Path ([IO.Path]::GetTempPath()) ([guid]::NewGuid().ToString())
New-Item -ItemType Directory -Path $dir | Out-Null
$arquivo=Join-Path $dir 'dados.json'
try {
 & pwsh -NoProfile -File ./app.ps1 -Acao listar -Arquivo $arquivo | Out-Null
 if($LASTEXITCODE -ne 0) { throw 'Falha ao listar vazio' }
 & pwsh -NoProfile -File ./app.ps1 -Acao adicionar -Arquivo $arquivo -Nome 'Teste' -Detalhe '2027-01-31' -Quantidade 2 | Out-Null
 if($LASTEXITCODE -ne 0) { throw 'Falha ao adicionar' }
 $itens=@(ConvertFrom-Json -InputObject (Get-Content -Raw $arquivo))
 if($itens.Count -ne 1 -or $itens[0].nome -ne 'Teste') { throw 'Registro incorreto' }
 & pwsh -NoProfile -File ./app.ps1 -Acao adicionar -Arquivo $arquivo -Nome 'Outro' -Detalhe '2027-01-31' -Quantidade 0 2>$null
 if($LASTEXITCODE -eq 0) { throw 'Aceitou quantidade inválida' }
 & pwsh -NoProfile -File ./app.ps1 -Acao excluir -Arquivo $arquivo -Indice 0 2>$null
 if($LASTEXITCODE -eq 0) { throw 'Aceitou índice inválido' }
 $resultado=& pwsh -NoProfile -File ./app.ps1 -Acao listar -Arquivo $arquivo
 if($LASTEXITCODE -ne 0 -or $resultado -notmatch 'Teste') { throw 'Listagem incorreta' }
 & pwsh -NoProfile -File ./app.ps1 -Acao adicionar -Arquivo $arquivo -Nome 'Vencido' -Detalhe '2000-01-01' -Quantidade 1 | Out-Null
 $resultado=@(& pwsh -NoProfile -File ./app.ps1 -Acao listar -Arquivo $arquivo)
 if ($resultado[0] -notmatch 'VENCIDO' -or $resultado[0] -notmatch 'Vencido') { throw 'Ordenação ou vencimento incorreto' }
 & pwsh -NoProfile -File ./app.ps1 -Acao excluir -Arquivo $arquivo -Indice 2 | Out-Null
 & pwsh -NoProfile -File ./app.ps1 -Acao excluir -Arquivo $arquivo -Indice 1 | Out-Null
 if($LASTEXITCODE -ne 0 -or (Get-Content -Raw $arquivo).Trim() -ne '[]') { throw 'Falha ao excluir' }
 $invalido='[{"nome":"Item fictício","quantidade":1}]'
 Set-Content -LiteralPath $arquivo -Value $invalido -NoNewline
 & pwsh -NoProfile -File ./app.ps1 -Acao adicionar -Arquivo $arquivo -Nome 'Amostra' -Detalhe '2028-02-29' -Quantidade 2 2>$null
 if($LASTEXITCODE -eq 0 -or (Get-Content -Raw $arquivo) -ne $invalido) { throw 'Alterou despensa incompatível' }
 Write-Output 'Testes concluídos com sucesso.'
} finally { Remove-Item -LiteralPath $dir -Recurse -Force }
