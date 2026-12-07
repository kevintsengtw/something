[CmdletBinding()]
param(
    [ValidateNotNullOrEmpty()]
    [string]$Destination = $PSScriptRoot
)

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'

# Pin the archive commit so the files match their SHA-256 hashes.
$archiveUrl = 'https://raw.githubusercontent.com/kevintsengtw/something/fd72697a6e3c25baf4432e0b81082f1e3951f502/ChatGPT-Windows-x64'
$partHashes = @(
    '7df2c6cd055c8a51c9a1618a898e18c4c3f3f9bdca1dc9c15fb4359dc80b9131'
    'f0beab9fbdf818432f285d0f270f3b15eec80d8c291e34d39e624274fecc5000'
    '1660d5235c57eb59baff85a1dc2c2ec54b57daf7028f7f28febdc7f21bb275bd'
    '39f7cb988849741102b28c06fd2f459fc98859ca9e57487610aeb649690428b3'
    'b74e3282c8258632d95ec98735ef55c8b951fbdd2d884c23b655072cc7f5e33b'
    '205b04ed8c6e6e0db43f6862cc616a75e87f49ed6791183c916ce53953db2cd7'
    'a383ffb128ed17937c6a95196d8de4bb5c1ef338b83e48a16a56552bfde24146'
    '87044b010e4d789d4f8adc3b2698803c4106eab1b978cece7471654dd603a026'
    'ab99341025bd3652dda84c3ee0d5920b8b3f53cf9a32c3421e673161f35f9d2d'
    '4d713d42fe003360336263e4f8682e094cb428323e5810a6e54c3852e04f28e9'
    '9dca6be18e29610474474325fb9ef8fc6db12ccb2efb05c6a4367e9af2b5dd83'
    '5ce1058c30f82bc1ad3cb71382e3fe3fbe62e92ac43234d840444a9eb1da4b3f'
    'c118c47fb12a09029672f2dea4d4a50cc8562f84c7790e7935649712bf93b791'
    '97544497fa3df9edc257316395a84136b176ad8ff5c57721f8ce3bca570d4dd9'
    'ceab9ec709787fac6306735184701012ff03ce0ffdc40c9ee4d55ab120a9e15e'
    'f169dcd4402afc3b2b4b62a5fbad2f39f50ec506affc0182d1b1a6dff0112493'
    'a2475d7750a9e5a3ee0a75460a7f152532f4ecac2a8a8ee49d9b106db0a2993e'
    '76001c8fedab8c8d30d12ba3faadafa6f6c213e15de8da333b8863d03592251c'
    '6fb33734b4a550096a2982177f12bbe31b0ea16424a723ab1c4a46561455b886'
    '80f3d22e474744d1273caec6fd64c396f37113b010d76173ccdea654e1b37ec2'
    '11342b2c4fc896cb2c0b735353118fb2f7b5b71bd3047299503044225acc0541'
    'c79b1a3550ad9ff09484b410298712192516062ac325a92f7751b88419501543'
    '80b45fee1f3b487256409aaab450b9668dd7b55c18956a0a268195cb0e1267e5'
    '6b819445c2f410ccaa3b1531e8821985cce0522d50fb137b7d6bc2af65af4127'
    '83f26f7295da734e44c9f958790faf8c6df9c8d84fac07a8eec04b08011bb4bf'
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
