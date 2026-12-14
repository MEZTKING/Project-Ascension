# Restore only a minimized QA viewport before Studio MCP screenshot tests.
Add-Type -Namespace Ascension -Name Window -MemberDefinition @'
[System.Runtime.InteropServices.DllImport("user32.dll")]
public static extern bool IsIconic(System.IntPtr h);
[System.Runtime.InteropServices.DllImport("user32.dll")]
public static extern bool ShowWindowAsync(System.IntPtr h, int cmd);
'@
$place = Join-Path (Split-Path $PSScriptRoot) "AscensionQA.rbxlx"
$studio = Get-Process RobloxStudioBeta | Where-Object { $_.MainWindowTitle.StartsWith("$place - ") }
if (-not $studio) { throw "Open $place in Studio first." }
foreach ($instance in $studio) {
    $handle = $instance.MainWindowHandle
    if ([Ascension.Window]::IsIconic($handle)) {
        [void][Ascension.Window]::ShowWindowAsync($handle, 9)
        Start-Sleep -Milliseconds 800
        if ([Ascension.Window]::IsIconic($handle)) { throw "Studio is still minimized." }
    }
}
