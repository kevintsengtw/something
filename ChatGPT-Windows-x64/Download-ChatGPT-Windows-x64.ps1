[CmdletBinding()]
param(
    [ValidateNotNullOrEmpty()]
    [string]$Destination = $PSScriptRoot
)

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'

# Pin the archive commit so the files match their SHA-256 hashes.
$archiveUrl = 'https://raw.githubusercontent.com/kevintsengtw/something/b2c41afb73db10fb9fd778f378878abf4287d127/ChatGPT-Windows-x64'
$partHashes = @(
    'b20b6f252a5eeff8fbd6040e90971c45b17f87965e6f11f0c934d252ff13543e'
    '16366a89ea38762d821a07ce91f4d4b37c2727135fcce59464eed78869f88e2e'
    'a24579bf0a529c82572e1ff698614f6c18a2dd847efdac2218e1fbf4265fce86'
    '6a5b9978c9cbefd43b7b95f9a7f4a75d3ff38a21a743916dc55ff2b222ffe634'
    '1f2ec305b21767197e16ba9a07670c6e900d17244e115029a652532a118cfed6'
    'acc3a7868abc335e82f1026eb7736c56f51d7f634f99accfeeb1242d0d07f2e2'
    '0ae1f8ada049502c27b362f8f18abb922c22fd5a62cbce0763abf2af693bde49'
    '7d0cae61c7ad5e9920765a7fe9ab26dddaf6ecb2944df6e29c2358964dbb3773'
    '04d59dfc45e015c2be1ab4c1e54a70ee49439174ae7922ccfbed9b9aec478473'
    'b1fda087824dfcd63cdeac5f0c4f27648e88163334738962c4609cb854f56db3'
    'b2d11ec27da54cadfff45876f92344746fa84fa6beaa7f19bd97fe89712ebc0d'
    'fe6e155a30264dd78fe10930df17271ff8a3a3834aa23b2a3506d76db8a48d9b'
    '4ef4a7e1e8a48d6eb03ccc20d86c6beeb1092408ea7d70b604535a26c63f299b'
    '14f9729a4a6dcfa1607ff82193dd328d051c66ea0de70ff8af5015311dbc0a36'
    'a681409057b7ae61ff59bbfbd7f12329630cd0e633ff0987e9fd4e328935f226'
    'e9351c4890cde96b3fff7f5cc1818b2b5871403e63ac050ca61c85619dd873d4'
    'd763b717db0e619ba7febe8ba1ed5c0c0d0cdeb297af476713a8b0701fea6659'
    '60a9dbfb9271f4263734d58cfb0a4158297d9034cdd9406efc2c37729c06ac6a'
    'f45d5c99026c0993a97c43a9e796bc51f579e7b396d8bec862dcc1f17fc29e17'
    '063838daade3c2cc9459a6f099d204d945736346c6024ddfd40db5738cbe890f'
    '90e81539618bf413e5366061e99811bbc13f96b59510f2d3af09277bebca1eb2'
    '95764dfe2d680b9b38ccfc02e29330be256bb326d8c497d133bbc666e1968994'
    'e6433627f7ba96201256569ade0a61d884474d3e0292dfb50a20f36904110840'
    '7fb94c2ff5edfe0226785c22223f96ce6f6f20ce36aec7b7d48e66e9c89a4b7f'
    '923dfb82118d898887784428810938d10a1d573b674d1f2df3e9b486b2b2d468'
)

$destinationPath = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Destination)
[void][System.IO.Directory]::CreateDirectory($destinationPath)

$pending = @(
    for ($index = 0; $index -lt $partHashes.Count; $index++) {
        $name = 'ChatGPT-Windows-x64.zip.{0:000}' -f ($index + 1)
        $path = Join-Path $destinationPath $name

        if (Test-Path -LiteralPath $path) {
            if (-not (Test-Path -LiteralPath $path -PathType Leaf)) {
                throw "The download path is occupied by a directory: $path"
            }
            if ((Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash -eq $partHashes[$index]) {
                Write-Host "Already verified: $name"
                continue
            }
        }

        [pscustomobject]@{
            Name = $name
            Path = $path
            Hash = $partHashes[$index]
        }
    }
)

for ($index = 0; $index -lt $pending.Count; $index++) {
    $part = $pending[$index]
    $temporaryPath = '{0}.{1}.partial' -f $part.Path, ([guid]::NewGuid().ToString('N'))
    Write-Host ('Downloading {0}/{1}: {2}' -f ($index + 1), $pending.Count, $part.Name)

    try {
        Invoke-WebRequest -Uri "$archiveUrl/$($part.Name)" -OutFile $temporaryPath -UseBasicParsing
        if ((Get-FileHash -LiteralPath $temporaryPath -Algorithm SHA256).Hash -ne $part.Hash) {
            throw 'The downloaded file does not match its expected SHA-256 hash.'
        }
        Move-Item -LiteralPath $temporaryPath -Destination $part.Path -Force
    } catch {
        throw "Download failed for $($part.Name). $($_.Exception.Message) Run the script again to resume."
    } finally {
        if (Test-Path -LiteralPath $temporaryPath) {
            Remove-Item -LiteralPath $temporaryPath -Force
        }
    }

    if ($index + 1 -lt $pending.Count) {
        $seconds = Get-Random -Minimum 5 -Maximum 21
        Write-Host "Waiting $seconds seconds before the next download."
        Start-Sleep -Seconds $seconds
    }
}

Write-Host "All $($partHashes.Count) parts are ready in: $destinationPath"
