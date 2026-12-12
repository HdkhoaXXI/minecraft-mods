<# foxweights.ps1 - Tinh trong so domino cho ban do 3D (wiki muc 20) tu MA NGUON, khong gan tay.
   Chay:  .\tools\foxweights.ps1        (trong thu muc repo)
   Ket qua: foxwiki_weights.json o goc repo (wiki tu doc qua server fw -serve).

   Trong so day "luat mod -> node MC" = kieu can thiep x do lan
   - Do lan: so cho trong ma MC 26.3 da giai ma (Loom genSources) dung toi ham/truong cua node MC,
     chuan hoa log(1+n) / log(1+n_max). Bieu thuc tim cua tung node: tools\foxwiki_symbols.json
   - Kieu can thiep: neu code mod co dong '// foxwiki: <luat_mod> > <node_mc>' ngay tren mot Mixin,
     doc annotation (@Overwrite 1.0, @Redirect / @WrapOperation / @Inject cancellable 0.8,
     @ModifyArg / @ModifyVariable / @ModifyReturnValue 0.5, @Inject 0.3).
     Chua co code thi dung nhan tren ban do: thay the 1.0, sua 0.5, them moi 0.3.
   Day giua hai luat mod va day ban tach <-> node goc = 1 (rang buoc logic day du). #>
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '..')).ProviderPath
$cfg = Get-Content -LiteralPath (Join-Path $PSScriptRoot 'foxwiki_symbols.json') -Raw -Encoding UTF8 | ConvertFrom-Json
Add-Type -AssemblyName System.IO.Compression.FileSystem

# 1. Tim sources jar cua Minecraft (do Loom genSources tao)
$jars = @(Get-ChildItem -LiteralPath (Join-Path $root '.gradle\loom-cache\minecraftMaven') -Recurse -Filter '*-sources.jar' -ErrorAction SilentlyContinue)
if ($jars.Count -eq 0) { Write-Host 'Khong thay *-sources.jar. Chay genSources truoc.' -ForegroundColor Red; exit 1 }
Write-Host "Doc $($jars.Count) sources jar..."

# 2. Dem so cho dung cho tung node MC
$names = @($cfg.mc.PSObject.Properties | ForEach-Object { $_.Name })
$rx = @{}; $count = @{}
foreach ($n in $names) { $rx[$n] = New-Object Text.RegularExpressions.Regex($cfg.mc.$n, 'Compiled'); $count[$n] = 0 }
$files = 0
foreach ($jar in $jars) {
    $zip = [IO.Compression.ZipFile]::OpenRead($jar.FullName)
    try {
        foreach ($entry in $zip.Entries) {
            if (-not $entry.FullName.EndsWith('.java')) { continue }
            $reader = New-Object IO.StreamReader($entry.Open(), [Text.Encoding]::UTF8)
            $text = $reader.ReadToEnd(); $reader.Close(); $files++
            foreach ($n in $names) { $count[$n] += $rx[$n].Matches($text).Count }
        }
    } finally { $zip.Dispose() }
}
$max = ($count.Values | Measure-Object -Maximum).Maximum
$spread = [ordered]@{}
foreach ($n in $names) {
    $w = if ($max -gt 0) { [Math]::Log(1 + $count[$n]) / [Math]::Log(1 + $max) } else { 0 }
    $spread[$n] = [ordered]@{ count = $count[$n]; w = [Math]::Round($w, 3) }
}

# 3. Doc annotation Mixin trong code mod (neu co)
$kind = $cfg.kieu_can_thiep
$mixins = @()
Get-ChildItem -LiteralPath (Join-Path $root 'src') -Recurse -Filter '*.java' -ErrorAction SilentlyContinue | ForEach-Object {
    $lines = @(Get-Content -LiteralPath $_.FullName -Encoding UTF8)
    for ($i = 0; $i -lt $lines.Count; $i++) {
        if ($lines[$i] -notmatch '//\s*foxwiki:\s*([a-z0-9_]+)\s*>\s*([a-z0-9_]+)') { continue }
        $mod = $Matches[1]; $mc = $Matches[2]; $k = $null
        for ($j = $i + 1; $j -lt [Math]::Min($i + 8, $lines.Count) -and -not $k; $j++) {
            $l = $lines[$j]
            if ($l -match '@Overwrite') { $k = 'Overwrite' }
            elseif ($l -match '@WrapOperation') { $k = 'WrapOperation' }
            elseif ($l -match '@Redirect') { $k = 'Redirect' }
            elseif ($l -match '@ModifyReturnValue') { $k = 'ModifyReturnValue' }
            elseif ($l -match '@ModifyArg') { $k = 'ModifyArg' }
            elseif ($l -match '@ModifyVariable') { $k = 'ModifyVariable' }
            elseif ($l -match '@Inject') { $k = 'Inject'; if (($lines[$j..([Math]::Min($j + 3, $lines.Count - 1))] -join ' ') -match 'cancellable\s*=\s*true') { $k = 'InjectCancellable' } }
        }
        if ($k) { $mixins += [ordered]@{ mod = $mod; mc = $mc; kind = $k; w = $kind.$k; file = $_.FullName.Substring($root.Length + 1) } }
    }
}

$types = [ordered]@{ r = $kind.r; m = $kind.m; a = $kind.a }
$out = [ordered]@{
    generated = (Get-Date).ToUniversalTime().ToString('o'); source = 'Minecraft 26.3 sources jar'; javaFiles = $files
    spread = $spread; types = $types; mixins = @($mixins)
}
$path = Join-Path $root 'foxwiki_weights.json'
[IO.File]::WriteAllText($path, ($out | ConvertTo-Json -Depth 5), (New-Object Text.UTF8Encoding($false)))
Write-Host "Xong: $files file .java, $($names.Count) node MC, $($mixins.Count) Mixin co danh dau -> foxwiki_weights.json" -ForegroundColor Green
