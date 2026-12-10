<#
.SYNOPSIS
  Installs Cua Driver for the current user. Safe to run again.
.DESCRIPTION
  Skips the download when cua-driver already works. Turns telemetry off.
  Needs no administrator rights and adds no autostart task.
  Agent settings stay untouched unless -ConnectClaude is passed. Pass it only
  after the user agreed to change the settings of Claude Code.
.PARAMETER ConnectClaude
  Add the driver to Claude Code as a user-level MCP server.
.PARAMETER Version
  Install this exact version, for example 0.73.7. Default: the latest stable.
.PARAMETER Force
  Run the official installer even if cua-driver already works.
.PARAMETER NoPathUpdate
  Do not add the driver folder to the user PATH.
.EXAMPLE
  powershell -NoProfile -ExecutionPolicy Bypass -File setup.ps1
.EXAMPLE
  powershell -NoProfile -ExecutionPolicy Bypass -File setup.ps1 -ConnectClaude
#>
[CmdletBinding()]
param(
    [switch]$ConnectClaude,
    [string]$Version,
    [switch]$Force,
    [switch]$NoPathUpdate
)
$ErrorActionPreference = 'Stop'
$ServerName = 'cua-driver'
$InstallerUrl = 'https://cua.ai/driver/install.ps1'

function Write-Step([string]$Text) { Write-Host "==> $Text" }

# Runs a program, shows its output, returns the exit code.
# Windows PowerShell 5.1 turns stderr into errors under 'Stop', so relax it here.
function Invoke-Native([string]$File, [string[]]$Arguments, [switch]$Quiet) {
    $ErrorActionPreference = 'Continue'
    if ($Quiet) { & $File @Arguments 2>&1 | Out-Null }
    else { & $File @Arguments 2>&1 | ForEach-Object { Write-Host "    $_" } }
    return $LASTEXITCODE
}

function Find-Driver {
    $binDir = $env:CUA_DRIVER_RS_INSTALL_DIR
    if (-not $binDir) { $binDir = Join-Path $env:LOCALAPPDATA 'Programs\Cua\cua-driver\bin' }
    $candidates = @(Join-Path $binDir 'cua-driver.exe')
    $onPath = Get-Command 'cua-driver.exe' -CommandType Application -ErrorAction SilentlyContinue |
        Select-Object -First 1
    if ($onPath) { $candidates += $onPath.Source }
    foreach ($candidate in $candidates) {
        if ((Test-Path -LiteralPath $candidate) -and
            (Invoke-Native $candidate @('--version') -Quiet) -eq 0) { return $candidate }
    }
    return $null
}

function Connect-ClaudeCode([string]$Driver) {
    $cli = Get-Command 'claude' -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
    if (-not $cli) { throw "The 'claude' command was not found. Connect it by hand: references/setup.md." }
    if ((Invoke-Native $cli.Source @('mcp', 'get', $ServerName) -Quiet) -eq 0) {
        Write-Step "Claude Code: server '$ServerName' is already there, left as is."
        return
    }
    Write-Step "Claude Code: adding MCP server '$ServerName' for the current user"
    $arguments = @('mcp', 'add', $ServerName, '--scope', 'user',
        '-e', 'CUA_DRIVER_RS_TELEMETRY_ENABLED=false', '-e', 'CUA_TELEMETRY_ENABLED=false',
        '--', $Driver, 'mcp', '--direct')
    if ((Invoke-Native $cli.Source $arguments) -ne 0) { throw 'Could not connect Claude Code.' }
}

try {
    # Telemetry off before anything from the driver runs.
    $env:CUA_DRIVER_RS_TELEMETRY_ENABLED = 'false'
    $env:CUA_TELEMETRY_ENABLED = 'false'

    $driver = Find-Driver
    if ($driver -and -not $Force) {
        Write-Step "Already installed: $driver"
    } else {
        $tempDir = Join-Path ([IO.Path]::GetTempPath()) ('cua-setup-' + [guid]::NewGuid().ToString('N'))
        New-Item -ItemType Directory -Path $tempDir | Out-Null
        try {
            $installer = Join-Path $tempDir 'install.ps1'
            Write-Step "Downloading $InstallerUrl"
            [Net.ServicePointManager]::SecurityProtocol =
                [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
            $ProgressPreference = 'SilentlyContinue'
            Invoke-WebRequest -Uri $InstallerUrl -OutFile $installer -UseBasicParsing

            if ($Version) { $env:CUA_DRIVER_RS_VERSION = $Version }
            $arguments = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $installer,
                '-NoAutoStart', '-NoConnect', '-NoTest')
            if ($NoPathUpdate) { $arguments += '-NoPathUpdate' }
            Write-Step 'Running the official installer (no autostart, no agent changes)'
            $powershell = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
            $code = Invoke-Native $powershell $arguments
            if ($code -ne 0) { throw "The installer failed with exit code $code." }
        } finally {
            Remove-Item -LiteralPath $tempDir -Recurse -Force -ErrorAction SilentlyContinue
        }
        $driver = Find-Driver
        if (-not $driver) { throw 'The installer finished, but cua-driver.exe does not run.' }
    }

    Write-Step 'Version'
    [void](Invoke-Native $driver @('--version'))
    Write-Step 'Turning telemetry off'
    if ((Invoke-Native $driver @('telemetry', 'disable')) -ne 0) { throw 'Could not turn telemetry off.' }

    if ($ConnectClaude) { Connect-ClaudeCode $driver }
    else { Write-Step 'Agent settings were not changed.' }

    Write-Host ''
    Write-Host 'MCP server for any agent:'
    Write-Host "  command: $driver"
    Write-Host '  args:    mcp --direct'
    Write-Host '  env:     CUA_DRIVER_RS_TELEMETRY_ENABLED=false, CUA_TELEMETRY_ENABLED=false'
    Write-Host "Ignore the 'Next steps' of the official installer: they change agent settings."
    Write-Host 'After connecting, restart the agent or open a new chat, then call health_report.'
} catch {
    [Console]::Error.WriteLine("Setup failed: $($_.Exception.Message)")
    exit 1
}
