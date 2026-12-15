$ErrorActionPreference = 'Stop'

$launcher = $env:STEAM_CONTROLLER_SUPPORT_LAUNCHER
$ini = $env:STEAM_CONTROLLER_SUPPORT_INI
if (-not $launcher -or -not (Test-Path -LiteralPath $launcher)) {
    throw 'The Jaxe launcher path was not supplied or does not exist.'
}

$source = [IO.File]::ReadAllText($launcher)
$original = $source
$choices = "Add-Choice `$sec 'Controls' 'Controls' @\([^)]*'Controller only'\)"
if ($source -notmatch [regex]::Escape("'Steam Controller Support'")) {
    $source = [regex]::Replace(
        $source,
        $choices,
        "`$0".Replace("'Controller only')", "'Controller only', 'Steam Controller Support')"),
        [Text.RegularExpressions.RegexOptions]::None,
        [TimeSpan]::FromSeconds(2)
    )
    if ($source -eq $original) {
        throw 'Could not find the Controls menu choice to extend; no launcher changes were written.'
    }
}

$backendLine = "if (`$s.Controls -eq 'Steam Controller Support') { `$e.JAXE_INPUT_BACKEND = 'steam-controller-support' }"
if (-not $source.Contains($backendLine)) {
    $controlsSwitch = '(?m)^(\s*\$e\.JAXE_CONTROLS = switch \(\$s\.Controls\) \{[^\r\n]*\})'
    $source = [regex]::Replace(
        $source,
        $controlsSwitch,
        ('$1' + "`r`n    " + $backendLine),
        [Text.RegularExpressions.RegexOptions]::None,
        [TimeSpan]::FromSeconds(2)
    )
    if (-not $source.Contains($backendLine)) {
        throw 'Could not find the Controls environment mapping; no launcher changes were written.'
    }
}

if ($source -ne $original) {
    $backup = "$launcher.before-steam-controller-support"
    if (-not (Test-Path -LiteralPath $backup)) {
        [IO.File]::Copy($launcher, $backup)
    }
    [IO.File]::WriteAllText($launcher, $source, [Text.UTF8Encoding]::new($false))
}

if ($ini) {
    $lines = @()
    if (Test-Path -LiteralPath $ini) {
        $lines = @(Get-Content -LiteralPath $ini | Where-Object { $_ -notmatch '^\s*Controls\s*=' })
    }
    $lines += 'Controls=Steam Controller Support'
    [IO.File]::WriteAllLines($ini, $lines, [Text.UTF8Encoding]::new($false))
}
