param(
 [Parameter(Mandatory=$true)][ValidateSet('adicionar','listar','excluir')][string]$Acao,
 [string]$Arquivo='dados.json', [string]$Nome='', [string]$Detalhe='',
 [double]$Quantidade=0, [double]$Porcoes=0, [int]$Indice=0
)
$ErrorActionPreference='Stop'
function ValidarData([string]$valor) {
 $data=[datetime]::MinValue
 return [datetime]::TryParseExact($valor,'yyyy-MM-dd',[Globalization.CultureInfo]::InvariantCulture,[Globalization.DateTimeStyles]::None,[ref]$data)
}
try {
 $dados=@()
 if (Test-Path -LiteralPath $Arquivo) {
   $texto=Get-Content -LiteralPath $Arquivo -Raw -Encoding UTF8
   $dados=ConvertFrom-Json -InputObject $texto -NoEnumerate
   if ($dados -isnot [array]) { throw 'Arquivo deve conter uma lista JSON.' }
   foreach ($item in $dados) {
     if ($item -isnot [pscustomobject] -or $item.nome -isnot [string] -or
         [string]::IsNullOrWhiteSpace($item.nome) -or $item.validade -isnot [string] -or
         -not (ValidarData $item.validade) -or
         ($item.quantidade -isnot [int] -and $item.quantidade -isnot [long] -and $item.quantidade -isnot [double]) -or
         -not [double]::IsFinite($item.quantidade) -or $item.quantidade -le 0) {
       throw 'Arquivo contém um item de despensa inválido.'
     }
   }
 }
 switch ($Acao) {
  'adicionar' {
   if ([string]::IsNullOrWhiteSpace($Nome) -or [string]::IsNullOrWhiteSpace($Detalhe)) { throw 'Nome e detalhe são obrigatórios.' }
   if ([double]::IsNaN($Quantidade) -or [double]::IsInfinity($Quantidade) -or $Quantidade -le 0) { throw 'Quantidade deve ser positiva e finita.' }
   if (-not (ValidarData $Detalhe)) { throw 'Validade deve ser uma data AAAA-MM-DD válida.' }
   $item=[ordered]@{nome=$Nome; validade=$Detalhe; quantidade=$Quantidade}
   $dados+= $item
  }
  'excluir' {
   if ($Indice -lt 1 -or $Indice -gt $dados.Count) { throw 'Índice inexistente.' }
   $novo=@(); for($i=0;$i -lt $dados.Count;$i++){ if($i -ne ($Indice-1)){ $novo+= $dados[$i] } }; $dados=$novo
  }
  
 }
 if($Acao -in @('adicionar','excluir')) {
   $json=ConvertTo-Json -InputObject @($dados) -Depth 100 -WarningAction Stop
   $destino=[IO.Path]::GetFullPath($Arquivo)
   $temporario=Join-Path ([IO.Path]::GetDirectoryName($destino)) ('.despensa-'+[guid]::NewGuid().ToString('N')+'.tmp')
   $fluxo=[IO.File]::Open($temporario,[IO.FileMode]::CreateNew,[IO.FileAccess]::Write,[IO.FileShare]::None)
   try {
     try {
       $bytes=[Text.Encoding]::UTF8.GetBytes($json)
       $fluxo.Write($bytes,0,$bytes.Length)
     } finally { $fluxo.Dispose() }
     [IO.File]::Move($temporario,$destino,$true)
   } finally { [IO.File]::Delete($temporario) }
 }
 $ordenados=for($i=0;$i -lt $dados.Count;$i++){ [pscustomobject]@{indice=$i+1; item=$dados[$i]} }
 $hoje=[datetime]::Today
 foreach($r in ($ordenados | Sort-Object { $_.item.validade })) { $status=if([datetime]::ParseExact($r.item.validade,'yyyy-MM-dd',[Globalization.CultureInfo]::InvariantCulture).Date -lt $hoje){'VENCIDO'}else{'válido'}; Write-Output ("{0}: {1} — {2} — {3} — {4}" -f $r.indice,$r.item.nome,$r.item.quantidade,$r.item.validade,$status) }
} catch { [Console]::Error.WriteLine("Erro: $($_.Exception.Message)"); exit 1 }
