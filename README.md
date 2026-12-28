# Despensa em Dia

Versão inicial em desenvolvimento.

CLI local em PowerShell 7, sem módulos externos. Na pasta do projeto:

```powershell
pwsh -NoProfile -File app.ps1 -Arquivo amostra.json -Acao adicionar -Nome "Exemplo" -Detalhe "2027-01-31" -Quantidade 2
pwsh -NoProfile -File app.ps1 -Arquivo amostra.json -Acao listar
pwsh -NoProfile -File app.ps1 -Arquivo amostra.json -Acao excluir -Indice 1
pwsh -NoProfile -File teste.ps1
```

O campo detalhe representa validade AAAA-MM-DD.  O arquivo padrão é `dados.json` na pasta atual; informe `-Arquivo caminho.json` para escolher outro. Os índices mudam após exclusões.

Limites: uso individual offline, sem sincronização ou alertas; faça cópias do arquivo. Quantidades são valores numéricos positivos, sem unidade obrigatória. Os testes usam dados fictícios em uma pasta temporária.

A listagem ordena por validade e marca como VENCIDO quando a data é anterior à data local de hoje.

## Evidência de teste

A suíte e os ensaios com PowerShell 7.7.0 no Windows verificaram quantidades decimais, data bissexta, ordem, índices, exclusão e preservação de histórico incompatível.

## Pendências e privacidade

A leitura confere se o JSON é uma lista de itens com nome, data válida e quantidade positiva finita. A mutação grava primeiro um temporário na mesma pasta e só depois substitui o arquivo. A listagem não grava. Uso simultâneo, falha de energia e outros sistemas de arquivos seguem sem ensaio. Guarde cópias do JSON e use dados fictícios ao compartilhar relatos.

## Contribuição e licença

Inclua um JSON de amostra e o comando que reproduz o caso. Consulte a [licença MIT](LICENSE).
