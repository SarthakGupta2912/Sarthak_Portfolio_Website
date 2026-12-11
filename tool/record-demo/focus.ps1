param([string]$Mode = 'minimize', [string]$StateFile = '')
Add-Type -Namespace W -Name U -MemberDefinition @'
[DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
[DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr h,int c);
[DllImport("user32.dll")] public static extern bool BringWindowToTop(IntPtr h);
[DllImport("user32.dll")] public static extern bool EnumWindows(EnumWindowsProc cb, IntPtr l);
[DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
[DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern int GetWindowText(IntPtr h, System.Text.StringBuilder s, int n);
[DllImport("user32.dll")] public static extern bool IsWindowVisible(IntPtr h);
[DllImport("user32.dll")] public static extern bool IsIconic(IntPtr h);
public delegate bool EnumWindowsProc(IntPtr h, IntPtr l);
'@

if ($Mode -eq 'minimize') {
  $chromePids = @(Get-Process chrome -EA SilentlyContinue | ForEach-Object { $_.Id })
  $script:minimized = @()
  $cb = [W.U+EnumWindowsProc]{
    param($h, $l)
    if (-not [W.U]::IsWindowVisible($h)) { return $true }
    $sb = New-Object System.Text.StringBuilder 256
    [W.U]::GetWindowText($h, $sb, 256) | Out-Null
    if (-not $sb.ToString()) { return $true }
    $procId = 0
    [W.U]::GetWindowThreadProcessId($h, [ref]$procId) | Out-Null
    if ($chromePids -notcontains $procId) {
      [W.U]::ShowWindow($h, 6) | Out-Null
      $script:minimized += [int64]$h
    }
    return $true
  }
  [W.U]::EnumWindows($cb, [IntPtr]::Zero) | Out-Null
  if ($StateFile) { $script:minimized | ForEach-Object { "$_" } | Set-Content -Path $StateFile -Encoding ascii }
  Start-Sleep -Milliseconds 400
  $p = Get-Process chrome | Where-Object { $_.MainWindowHandle -ne 0 } | Select-Object -First 1
  if ($p) {
    [W.U]::ShowWindow($p.MainWindowHandle, 9) | Out-Null
    [W.U]::BringWindowToTop($p.MainWindowHandle) | Out-Null
    [W.U]::SetForegroundWindow($p.MainWindowHandle) | Out-Null
    Write-Output "focused chrome $($p.MainWindowHandle), minimized $($script:minimized.Count)"
  } else { Write-Output 'no chrome window found' }
} else {
  # restore: windows recorded at minimize time, else any iconic window of common apps
  $targets = @()
  if ($StateFile -and (Test-Path $StateFile)) { $targets = Get-Content $StateFile }
  if ($targets.Count -gt 0) {
    foreach ($t in $targets) { [W.U]::ShowWindow([IntPtr][int64]$t, 9) | Out-Null }
    Write-Output "restored $($targets.Count) windows"
  } else {
    $names = @('WindowsTerminal','studio64','brave')
    $pids = @(Get-Process $names -EA SilentlyContinue | ForEach-Object { $_.Id })
    $cb = [W.U+EnumWindowsProc]{
      param($h, $l)
      $procId = 0
      [W.U]::GetWindowThreadProcessId($h, [ref]$procId) | Out-Null
      if (($pids -contains $procId) -and [W.U]::IsIconic($h)) { [W.U]::ShowWindow($h, 9) | Out-Null }
      return $true
    }
    [W.U]::EnumWindows($cb, [IntPtr]::Zero) | Out-Null
    Write-Output 'restored iconic app windows'
  }
}
