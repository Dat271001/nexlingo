param(
    [Parameter(Mandatory = $true)][string]$Archive,
    [Parameter(Mandatory = $true)][string]$Output,
    [string]$BaselineReport
)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression.FileSystem
$archivePath = (Resolve-Path -LiteralPath $Archive).Path
$outputPath = [System.IO.Path]::GetFullPath($Output)
if ([string]::Equals($archivePath, $outputPath, [StringComparison]::OrdinalIgnoreCase)) {
    throw 'The report must not overwrite the input archive.'
}
if ([System.IO.Path]::GetExtension($outputPath) -ne '.json') {
    throw 'The report output must have a .json extension.'
}
$zip = [System.IO.Compression.ZipFile]::OpenRead($archivePath)
try {
    $entries = @($zip.Entries | Where-Object { $_.Name } | ForEach-Object {
        $stream = $_.Open()
        $sha = [System.Security.Cryptography.SHA256]::Create()
        try {
            $hash = [BitConverter]::ToString($sha.ComputeHash($stream)).Replace('-', '').ToLowerInvariant()
        } finally {
            $sha.Dispose()
            $stream.Dispose()
        }
        [pscustomobject]@{
            path = $_.FullName
            bytes = $_.Length
            compressedBytes = $_.CompressedLength
            sha256 = $hash
        }
    })
} finally {
    $zip.Dispose()
}

function Sum-Bytes($Items) {
    [long](($Items | Measure-Object bytes -Sum).Sum)
}

$native = @($entries | Where-Object path -Match '^(base/)?lib/[^/]+/[^/]+\.so$')
$assets = @($entries | Where-Object path -Match '^(base/)?assets/flutter_assets/')
$report = [ordered]@{
    archive = [System.IO.Path]::GetFileName($archivePath)
    archiveBytes = (Get-Item -LiteralPath $archivePath).Length
    archiveSha256 = (Get-FileHash -LiteralPath $archivePath -Algorithm SHA256).Hash.ToLowerInvariant()
    nativeBytes = Sum-Bytes $native
    arm64NativeBytes = Sum-Bytes @($native | Where-Object path -Match '/arm64-v8a/')
    flutterAssetsBytes = Sum-Bytes $assets
    dartAotBytes = Sum-Bytes @($native | Where-Object path -Match '/libapp\.so$')
    abis = @($native | ForEach-Object { ($_.path -split '/')[-2] } | Sort-Object -Unique)
    perAbi = @($native | Group-Object { ($_.path -split '/')[-2] } | ForEach-Object {
        [pscustomobject]@{ abi = $_.Name; bytes = Sum-Bytes $_.Group }
    })
    # ZIP compression is not Google Play's device-specific download calculation.
    estimatedPlayDownloadBytes = $null
    entries = $entries
}
if ($BaselineReport) {
    $baseline = Get-Content -LiteralPath $BaselineReport -Raw | ConvertFrom-Json
    $before = [System.Collections.Generic.Dictionary[string, object]]::new([StringComparer]::Ordinal)
    $after = [System.Collections.Generic.Dictionary[string, object]]::new([StringComparer]::Ordinal)
    foreach ($entry in $baseline.entries) { $before.Add($entry.path, $entry) }
    foreach ($entry in $entries) { $after.Add($entry.path, $entry) }
    $report.comparison = [ordered]@{
        baselineArchiveSha256 = $baseline.archiveSha256
        archiveBytesDelta = $report.archiveBytes - $baseline.archiveBytes
        nativeBytesDelta = $report.nativeBytes - $baseline.nativeBytes
        flutterAssetsBytesDelta = $report.flutterAssetsBytes - $baseline.flutterAssetsBytes
        dartAotBytesDelta = $report.dartAotBytes - $baseline.dartAotBytes
        removed = @($baseline.entries | Where-Object { -not $after.ContainsKey($_.path) })
        added = @($entries | Where-Object { -not $before.ContainsKey($_.path) })
        changed = @($entries | Where-Object {
            $before.ContainsKey($_.path) -and $before[$_.path].sha256 -ne $_.sha256
        })
        unchangedEntryCount = @($entries | Where-Object {
            $before.ContainsKey($_.path) -and $before[$_.path].sha256 -eq $_.sha256
        }).Count
    }
}
[System.IO.Directory]::CreateDirectory([System.IO.Path]::GetDirectoryName($outputPath)) | Out-Null
$report | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath $outputPath -Encoding UTF8
[pscustomobject]$report | Select-Object archive, archiveBytes, nativeBytes, arm64NativeBytes, flutterAssetsBytes, dartAotBytes, abis
