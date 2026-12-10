<#
.SYNOPSIS
  Fallback screenshot of the real screen (CopyFromScreen). Never sends input.
.DESCRIPTION
  Use when the Cua Driver window image is stale or does not show a popup menu.
  Captures all monitors by default. Prints one JSON line:
    path, origin_x, origin_y, width, height
  Screen position of an image pixel = origin + pixel (the image is not scaled).
.EXAMPLE
  powershell -NoProfile -ExecutionPolicy Bypass -File screenshot.ps1
.EXAMPLE
  powershell -NoProfile -ExecutionPolicy Bypass -File screenshot.ps1 -X 100 -Y 100 -Width 800 -Height 600
#>
[CmdletBinding()]
param(
    [string]$OutFile,
    [int]$X,
    [int]$Y,
    [int]$Width,
    [int]$Height,
    [ValidateRange(0, 10000)][int]$DelayMs = 0
)
$ErrorActionPreference = 'Stop'

try {
    Add-Type -AssemblyName System.Drawing
    if (-not ('WindowsControl.Native' -as [type])) {
        Add-Type -Namespace WindowsControl -Name Native -MemberDefinition @'
[DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
[DllImport("user32.dll")] public static extern System.IntPtr SetThreadDpiAwarenessContext(System.IntPtr value);
[DllImport("user32.dll")] public static extern int GetSystemMetrics(int index);
'@
    }
    # Real pixels at any display scale. Per-monitor awareness needs Windows 10 1703+.
    [void][WindowsControl.Native]::SetProcessDPIAware()
    try { [void][WindowsControl.Native]::SetThreadDpiAwarenessContext([IntPtr](-4)) } catch { }

    $given = @('X', 'Y', 'Width', 'Height' | Where-Object { $PSBoundParameters.ContainsKey($_) })
    if ($given.Count -eq 0) {
        # Bounds of the virtual screen: all monitors. The origin can be negative.
        $X = [WindowsControl.Native]::GetSystemMetrics(76)
        $Y = [WindowsControl.Native]::GetSystemMetrics(77)
        $Width = [WindowsControl.Native]::GetSystemMetrics(78)
        $Height = [WindowsControl.Native]::GetSystemMetrics(79)
    } elseif ($given.Count -ne 4) {
        throw 'Pass all of -X -Y -Width -Height, or none of them.'
    }
    if ($Width -le 0 -or $Height -le 0) { throw "Nothing to capture: ${Width}x${Height}." }

    if (-not $OutFile) {
        $OutFile = Join-Path ([IO.Path]::GetTempPath()) ('screen-{0:yyyyMMdd-HHmmss-fff}.png' -f (Get-Date))
    }
    $OutFile = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($OutFile)
    if ($DelayMs) { Start-Sleep -Milliseconds $DelayMs }

    $bitmap = New-Object System.Drawing.Bitmap $Width, $Height
    $graphics = [System.Drawing.Graphics]::FromImage($bitmap)
    try {
        $graphics.CopyFromScreen($X, $Y, 0, 0, $bitmap.Size)
        $bitmap.Save($OutFile, [System.Drawing.Imaging.ImageFormat]::Png)
    } finally {
        $graphics.Dispose()
        $bitmap.Dispose()
    }
    [ordered]@{ path = $OutFile; origin_x = $X; origin_y = $Y; width = $Width; height = $Height } |
        ConvertTo-Json -Compress
} catch {
    [Console]::Error.WriteLine("Screenshot failed: $($_.Exception.Message)")
    [Console]::Error.WriteLine('If the screen is locked or the remote session is disconnected, stop and tell the user.')
    exit 1
}
