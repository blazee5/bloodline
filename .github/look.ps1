$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Windows.Forms, System.Drawing
Add-Type -Namespace Host -Name Window -MemberDefinition '[DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr window, int how);'
$app = "$(Resolve-Path bloodline.exe)"
$failed = @()
$others = @(Get-Process bloodline -ErrorAction SilentlyContinue | ForEach-Object Id)

function Check($what, $good) {
    "$(if ($good) { 'ok  ' } else { 'FAIL' }) $what" | Tee-Object -Append look-checks.txt
    if (-not $good) { $script:failed += $what }
}

function Shot($name) {
    $box = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds
    $image = New-Object System.Drawing.Bitmap $box.Width, $box.Height
    [System.Drawing.Graphics]::FromImage($image).CopyFromScreen(0, 0, 0, 0, $image.Size)
    $image.Save((Join-Path $PWD "look-$name.png"))
}

function Keys($text, $wait = 1200) {
    [System.Windows.Forms.SendKeys]::SendWait($text)
    Start-Sleep -Milliseconds $wait
}

function Load($process) {
    $process.Refresh()
    $before = $process.TotalProcessorTime.TotalMilliseconds
    Start-Sleep 5
    $process.Refresh()
    [int](($process.TotalProcessorTime.TotalMilliseconds - $before) / 50)
}

function Wait-For($seconds, $what) {
    for ($i = 0; $i -lt $seconds * 5; $i++) {
        if (& $what) { return $true }
        Start-Sleep -Milliseconds 200
    }
    $false
}

& cmd /c "bloodline.exe --version > look-version.txt 2>&1"
Check 'the version goes to a file' ((Get-Content -Raw look-version.txt) -match '^bloodline \d')
Check 'the version goes to a pipe' ("$(& $app --version | Out-String)" -match '^bloodline \d')
& cmd /c "bloodline.exe --nope 2> look-error.txt"
Check 'an unknown option is told' ((Get-Content -Raw look-error.txt) -match 'unknown option')

$run = Start-Process $app -ArgumentList '--headless-screenshot', 'look-headless.png', '--', 'cmd.exe', '/c', 'echo привет & ver' -PassThru
Check 'a headless picture is made' ($run.WaitForExit(60000) -and (Test-Path look-headless.png))
if (-not $run.HasExited) { $run.Kill() }

$window = Start-Process $app -ArgumentList '--fresh', '-d', 'C:\Windows' -PassThru
Start-Sleep 9
Keys 'Get-Date -Format yyyy{ENTER}'
Keys 'cmd /c exit 7{ENTER}'
Keys 'ls nope{ENTER}'
Keys 'if {(}1{)} {{}{ENTER}'
Keys '"two lines" {}}{ENTER}'
Keys 'echo one two three^{LEFT}^{LEFT}^{BACKSPACE}{ENTER}'
Shot 1
Keys '^+p'
Shot 2
Keys '{ESC}'
Keys '^+%t'
Check 'a theme is saved' (Wait-For 5 { (Test-Path "$env:APPDATA\bloodline\settings.toml") -and (Get-Content -Raw "$env:APPDATA\bloodline\settings.toml") -match 'catppuccin' })
Keys '^+d' 6000
Keys 'cmd /c dir{ENTER}'
Keys '%+{LEFT}'
Keys 'echo left{ENTER}'
Keys '^+r'
Keys 'date'
Shot 3
Keys '{ESC}'
Start-Sleep 5
$shown = Load $window
[void][Host.Window]::ShowWindow($window.MainWindowHandle, 6)
Start-Sleep 6
$hidden = Load $window
[void][Host.Window]::ShowWindow($window.MainWindowHandle, 9)
Start-Sleep 1
"idle: $shown% of one core in front, $hidden% minimized, memory: $([int]($window.WorkingSet64 / 1MB)) MB" | Tee-Object -Append look-checks.txt
Check 'a minimized window rests' ($hidden -le 3)
Check 'it is still open' (-not $window.HasExited)
Keys '%{F4}' 2000
Check 'Alt+F4 closes it' ($window.WaitForExit(5000))
if (-not $window.HasExited) { $window.Kill() }

$old = Start-Process $app -ArgumentList '--', 'powershell.exe', '-NoLogo' -PassThru
Start-Sleep 9
Keys 'cmd /c exit 7{ENTER}'
Keys 'ls nope{ENTER}'
Keys 'echo old{ENTER}'
Shot 4
if (-not $old.HasExited) { $old.Kill() }

& explorer.exe $app
Start-Sleep 9
Keys 'cd \Windows{ENTER}'
Keys '^+t' 6000
Shot 5
Keys '%{F4}' 3000
Check 'the tabs are saved' (Test-Path "$env:LOCALAPPDATA\bloodline\session.json")
& explorer.exe $app
Start-Sleep 9
Shot 6
Get-Process bloodline -ErrorAction SilentlyContinue | Where-Object Id -NotIn $others | Stop-Process
if ($failed) { throw "failed: $($failed -join ', ')" }
exit 0
