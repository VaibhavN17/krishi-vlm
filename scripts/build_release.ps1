param(
  [string]$Version = "",
  [int]$BuildNumber = 0,
  [switch]$Universal,
  [switch]$UpdatePubspec
)

$ErrorActionPreference = "Stop"
$RepoRoot = Resolve-Path (Join-Path $PSScriptRoot "..")
Set-Location $RepoRoot

$pubspecPath = Join-Path $RepoRoot "pubspec.yaml"
$pubspecContent = Get-Content $pubspecPath -Raw
$match = [regex]::Match($pubspecContent, '(?m)^version:\s*([^\s+#]+)(?:\+(\d+))?')
if (-not $match.Success) {
  throw "Could not parse version from pubspec.yaml"
}

$currentName = $match.Groups[1].Value
$currentCode = if ($match.Groups[2].Success) { [int]$match.Groups[2].Value } else { 1 }

$targetName = if ($Version -ne "") { $Version.TrimStart('v', 'V') } else { $currentName }
$targetCode = if ($BuildNumber -gt 0) { $BuildNumber } else { $currentCode }

if ($UpdatePubspec -and ($targetName -ne $currentName -or $targetCode -ne $currentCode)) {
  $updatedPubspec = [regex]::Replace(
    $pubspecContent,
    '(?m)^version:\s*[^\r\n]+',
    "version: $targetName+$targetCode"
  )
  Set-Content -Path $pubspecPath -Value $updatedPubspec -NoNewline
  Write-Host "Updated pubspec.yaml version to $targetName+$targetCode"
}

Write-Host "Generating localizations..."
flutter gen-l10n --suppress-analytics

$buildArgs = @(
  "build", "apk", "--release",
  "--no-pub",
  "--build-name=$targetName",
  "--build-number=$targetCode",
  "--suppress-analytics"
)
if (-not $Universal) {
  $buildArgs += "--split-per-abi"
}

Write-Host "Building release APK v$targetName+$targetCode..."
& flutter @buildArgs
if ($LASTEXITCODE -ne 0) {
  throw "flutter build apk failed with exit code $LASTEXITCODE"
}

$releaseDir = Join-Path $RepoRoot "releases\v$targetName"
$apks = Get-ChildItem -Path $releaseDir -Filter "*.apk" -ErrorAction SilentlyContinue
Write-Host "`nArchived APKs in $releaseDir`:"
foreach ($apk in $apks) {
  $sizeMb = [math]::Round($apk.Length / 1MB, 2)
  Write-Host " - $($apk.Name) ($sizeMb MB)"
}

# Regenerate releases/README.md version index for GitHub
$releasesRoot = Join-Path $RepoRoot "releases"
$versionDirs = Get-ChildItem -Path $releasesRoot -Directory | Sort-Object Name -Descending
$lines = @(
  '# Sugarcane Leaf Doctor — APK Releases',
  '',
  'All built APK versions are automatically archived here by version folder so testers can download and install any release from GitHub.',
  '',
  '> **Which APK should I install?**',
  '> - Modern Android phones (most devices): `*-arm64-v8a-release.apk`',
  '> - Older 32-bit Android phones: `*-armeabi-v7a-release.apk`',
  '> - Android emulators (x86_64): `*-x86_64-release.apk`',
  '> - Universal APK (all ABIs, if built with `-Universal`): `*-release.apk`',
  '',
  '## Available Versions',
  '',
  '| Version | File | Size | SHA-256 |',
  '| :--- | :--- | :---: | :--- |'
)

foreach ($dir in $versionDirs) {
  $files = Get-ChildItem -Path $dir.FullName -Filter "*.apk" | Sort-Object Name
  foreach ($f in $files) {
    $sizeMb = "{0:N2} MB" -f ($f.Length / 1MB)
    $shaFile = "$($f.FullName).sha256"
    $shaShort = if (Test-Path $shaFile) { ((Get-Content $shaFile -Raw).Split(" ")[0]).Substring(0, 12) + "..." } else { "-" }
    $relPath = "$($dir.Name)/$($f.Name)"
    $lines += "| ``$($dir.Name)`` | [$($f.Name)]($relPath) | $sizeMb | ``$shaShort`` |"
  }
}

$readmePath = Join-Path $releasesRoot "README.md"
Set-Content -Path $readmePath -Value ($lines -join "`n") -Encoding UTF8
Write-Host "`nUpdated $readmePath"
