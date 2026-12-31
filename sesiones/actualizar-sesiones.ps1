# Genera sesiones.json automaticamente leyendo todas las subcarpetas de sesiones\
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
if (-not $root) { $root = (Get-Location).Path }

$items = @()

# 1. CSV sueltos en la raiz de sesiones/ (por ejemplo ModMaster - FC.csv)
Get-ChildItem -LiteralPath $root -File -Filter *.csv | ForEach-Object {
    $mp3 = Join-Path $root "$($_.BaseName).mp3"
    $mp3Red = Join-Path $root "$($_.BaseName) reducido.mp3"
    $audioFile = $null
    if (Test-Path -LiteralPath $mp3Red) { $audioFile = "$($_.BaseName) reducido.mp3" }
    elseif (Test-Path -LiteralPath $mp3) { $audioFile = "$($_.BaseName).mp3" }

    $items += [PSCustomObject]@{
        id       = ($_.BaseName -replace '[^a-zA-Z0-9]+', '-').ToLower().Trim('-')
        title    = $_.BaseName
        duration = ""
        csv      = $_.Name
        audio    = $audioFile
    }
}

# 2. Subcarpetas con su .csv y su .mp3 (priorizando "reducido")
Get-ChildItem -LiteralPath $root -Directory | ForEach-Object {
    $dir = $_
    $csv = Get-ChildItem -LiteralPath $dir.FullName -File -Filter *.csv | Select-Object -First 1
    if (-not $csv) { return }

    $mp3 = Get-ChildItem -LiteralPath $dir.FullName -File -Filter "*reducido*.mp3" | Select-Object -First 1
    if (-not $mp3) {
        $mp3 = Get-ChildItem -LiteralPath $dir.FullName -File -Filter *.mp3 | Select-Object -First 1
    }

    $dur = ""
    foreach ($line in (Get-Content -LiteralPath $csv.FullName -Encoding UTF8 -ErrorAction SilentlyContinue)) {
        if ($line -match 'Duraci') {
            $cols = $line -split ','
            for ($i = 1; $i -lt $cols.Count; $i++) {
                $val = ($cols[$i] -replace '"','').Trim()
                if ($val -match '^\d{1,2}:\d{2}(:\d{2})?$') { $dur = $val; break }
            }
            break
        }
    }

    $items += [PSCustomObject]@{
        id       = ($dir.Name -replace '[^a-zA-Z0-9]+', '-').ToLower().Trim('-')
        title    = $csv.BaseName
        duration = $dur
        csv      = "$($dir.Name)/$($csv.Name)"
        audio    = if ($mp3) { "$($dir.Name)/$($mp3.Name)" } else { $null }
    }
}

$outJson = Join-Path $root "sesiones.json"
$items | ConvertTo-Json -Depth 3 | Out-File -LiteralPath $outJson -Encoding UTF8
Write-Host "OK: sesiones.json actualizado con $($items.Count) sesiones." -ForegroundColor Green
