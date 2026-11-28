# write-config.ps1
# Normalizes .sda/project-config.json against the template:
# adds missing fields, preserves existing values.
#
# Usage:
#   .\write-config.ps1 `
#       -TemplateFile  ".sda/resources/project-config.example.json" `
#       -ConfigFile    ".sda/project-config.json"
#
# Adds fields missing from the config, and drops fields no longer shipped.
# Existing field values are preserved.

param(
    [Parameter(Mandatory)][string]$TemplateFile,
    [Parameter(Mandatory)][string]$ConfigFile
)

$ErrorActionPreference = 'Stop'

# Load template (source of defaults and schema)
$template = Get-Content $TemplateFile -Raw | ConvertFrom-Json

# Load existing config, or start from empty object
if (Test-Path $ConfigFile) {
    $config = Get-Content $ConfigFile -Raw | ConvertFrom-Json
} else {
    $config = [PSCustomObject]@{}
}

# --- Step 1: Add missing fields from template (deep merge, template wins for structure) ---
function Merge-Defaults {
    param($target, $source)
    foreach ($prop in $source.PSObject.Properties) {
        if ($null -eq $target.PSObject.Properties[$prop.Name]) {
            $target | Add-Member -NotePropertyName $prop.Name -NotePropertyValue $prop.Value
        } elseif ($prop.Value -is [PSCustomObject]) {
            Merge-Defaults $target.$($prop.Name) $prop.Value
        }
    }
}
Merge-Defaults $config $template

# --- Step 2: Set platform script paths (never override user values) ---
$platformPaths = [ordered]@{
    loadQaSecrets = '.sda/scripts/qa/load-qa-secrets.ps1'
    listQaSecrets = '.sda/scripts/qa/list-qa-secrets.ps1'
    qaSessionInit = '.sda/scripts/qa/qa-session-init.ps1'
    invokeHttp    = '.sda/scripts/qa/invoke-http.ps1'
}
$shippedPaths = @{
    loadQaSecrets = @('.sda/scripts/qa/load-qa-secrets.ps1', '.sda/scripts/qa/load-qa-secrets.sh')
    listQaSecrets = @('.sda/scripts/qa/list-qa-secrets.ps1', '.sda/scripts/qa/list-qa-secrets.sh')
    qaSessionInit = @('.sda/scripts/qa/qa-session-init.ps1', '.sda/scripts/qa/qa-session-init.sh')
    invokeHttp    = @('.sda/scripts/qa/invoke-http.ps1', '.sda/scripts/qa/invoke-http.sh')
}
foreach ($key in $platformPaths.Keys) {
    if ($null -eq $config.scripts.PSObject.Properties[$key]) {
        $config.scripts | Add-Member -NotePropertyName $key -NotePropertyValue $platformPaths[$key]
    } elseif ($config.scripts.$key -in $shippedPaths[$key]) {
        $config.scripts.$key = $platformPaths[$key]
    }
}

# --- Step 3: Drop retired fields ---
# A field no longer shipped is removed, so an old install cannot keep a stale path.
foreach ($key in @('docsIntegrity', 'readProjectTools', 'taskState', 'unitFileSize', 'workflow')) {
    if ($null -ne $config.scripts.PSObject.Properties[$key]) {
        $config.scripts.PSObject.Properties.Remove($key)
    }
}

# The workflow layer's paths are fixed and ship inside the sda-workflow-guide skill,
# so a config that still carries them would keep a field nothing reads.
if ($null -ne $config.paths) {
    foreach ($key in @('workflows')) {
        if ($null -ne $config.paths.PSObject.Properties[$key]) {
            $config.paths.PSObject.Properties.Remove($key)
        }
    }
}

# Retired top-level keys — nothing reads them; standards are ambient.
if ($null -ne $config.PSObject.Properties['standardsSkill']) {
    $config.PSObject.Properties.Remove('standardsSkill')
}

# Write result using a recursive serializer — avoids PS 5.1 ConvertTo-Json indent bugs
function Format-Json {
    param($obj, [int]$depth = 0)
    $pad   = '  ' * $depth
    $inner = '  ' * ($depth + 1)
    if ($null -eq $obj)                                          { return 'null' }
    if ($obj -is [bool])                                         { return $obj.ToString().ToLower() }
    if ($obj -is [int] -or $obj -is [long] -or
        $obj -is [double] -or $obj -is [decimal])                { return "$obj" }
    if ($obj -is [string])                                       { return '"' + ($obj -replace '\\','\\' -replace '"','\"') + '"' }
    if ($obj -is [PSCustomObject]) {
        $props = @($obj.PSObject.Properties)
        if ($props.Count -eq 0) { return '{}' }
        $entries = $props | ForEach-Object {
            $k = '"' + $_.Name + '"'
            $v = Format-Json $_.Value ($depth + 1)
            "$inner$k`: $v"
        }
        return "{`n$($entries -join ",`n")`n$pad}"
    }
    return '"' + "$obj" + '"'
}
(Format-Json $config) | Set-Content -Path $ConfigFile -NoNewline
Write-Output "project-config.json written: $ConfigFile"
