[CmdletBinding()]
param(
    [ValidateNotNullOrEmpty()]
    [string]$Destination = $PSScriptRoot
)

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'

# ChatGPT Windows x64 26.1209.5187.0 - keep the archive commit and hashes together.
$archiveUrl = 'https://raw.githubusercontent.com/kevintsengtw/something/c17206624f2448de37e2dadd465086306360962e/ChatGPT-Windows-x64'
$partHashes = @(
    '91c1fd7cc5e2368c0ec6a7b5322a6a868625db7dcc860863e1091d62fd05a7a1'
    'af8df8e17d4a75cce6acc2ce702b2a1b9d6f5b4a47984be4b7346c39a2bfabce'
    'cfc994783a6139d24e5ea8a3326632736dd5445fe75036fa01758fefd28cbf30'
    '9e2a72fa549c574b38d48e8c12b21cc0e692be9398e4e976c24d9b28d11a5070'
    'c81390f6232a592a81fd8bb7eb758b61e90937016913ed590b73e3f35ded31db'
    '2b7d7deb35b08cfeb5fabb7bfeb9f4689d92b8ba2c233028d60a43b672c16f31'
    '029021f0bbcfda85282602feb8b9400f99dd5550f839af2d869753f3d863104d'
    'fa317d0936c3449023a2766ec6c375e3b383d5211d23469d48590d64200821b6'
    'caf6b568abb08fe69fa53ad65d4b87cf2df76fc85e4493eb0b2debb3f7c63b79'
    '9bc0f22113cabe7ac3db3302f6adb9b422874746ef66e6b0f769cce38ac901c0'
    'd0ddec7c12a213ce56fcb257f833f5aca68c2528e9899df8d15953cbb2a3b423'
    '08e6ef3801a6566ce16196da6f70591d7db506959518108a883029758cb413ea'
    '21b815220196356682042ddbdb2bde0874b82952e8aae9e860e2e7e6e3243e30'
    'ee774801448a304195df2191fd0a90e5d722189585a1022d1f635d6a1e61d832'
    '293fa504058ca9f81d874c373993a85165bcf9917e73e3f998511c51e0259382'
    '2c8d46af9d31ef0f9b5368f04e260c62388c42c0f6565949660eba7faacf0964'
    'd90590bdad6d835a0114d94e30eaa17a59effe0fc2b8b6d0eda6e51da5a3ff29'
    'de349b5717f268312aa348b6cc6153aa547c2aafcfd6f463a9ba19b602c48993'
    'c76f4fc741c8ca652bfe243bb818d27c6db7291fc0f973ccded31db5c5865312'
    '46b6c3f967caca05394577c840028f6e68aac3255366b89868359ee202982e1e'
    '68a8ca9f1aa533ac559388d0fc6f8e3a0a2bac43b8ce45380bfa7959df8621be'
    'a110b75485577522e9cdc6cc26662b5e6a588d11cf413c45f75ef0740909be60'
    '757af07f161976067de3eaadb7b96294474febd2064a22ba4cfdf281848582f7'
    '85d3c48d065b0f5850a1e4724485892065da78479790aa22c8308271c8aa9350'
    '380f34d643a0275c682a62618ad7c6492cb43f9728fe5712a324b4f7b1bc6f86'
    '3b57ba764ca395db13401941be6b8df1187befbb1a25f1a7c16f7e2372fb644b'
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
