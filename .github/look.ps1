$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Windows.Forms, System.Drawing
$app = Resolve-Path bloodline.exe

function Shot($name) {
    $box = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds
    $image = New-Object System.Drawing.Bitmap $box.Width, $box.Height
    [System.Drawing.Graphics]::FromImage($image).CopyFromScreen(0, 0, 0, 0, $image.Size)
    $image.Save((Join-Path $PWD "look-$name.png"))
}

function Keys($text, $wait = 1500) {
    [System.Windows.Forms.SendKeys]::SendWait($text)
    Start-Sleep -Milliseconds $wait
}

& cmd /c "bloodline.exe --version > look-version.txt 2>&1"
Get-Content look-version.txt
$run = Start-Process $app -ArgumentList '--headless-screenshot', 'look-headless.png', '--', 'cmd.exe', '/c', 'bloodline.exe --version & ver' -PassThru -RedirectStandardError look-headless.txt
if (-not $run.WaitForExit(60000)) { $run.Kill(); 'headless run did not end' | Add-Content look-headless.txt }
Get-Content look-headless.txt

$window = Start-Process $app -ArgumentList '--fresh' -PassThru -RedirectStandardError look-window.txt
Start-Sleep 12
Shot 1
Keys 'Get-Date -Format yyyy{ENTER}'
Keys 'ls nope{ENTER}'
Keys 'if (1) {{}{ENTER}'
Keys '"two lines" {}}{ENTER}'
Shot 2
Keys '^+p'
Shot 3
Keys '{ESC}'
Keys '^+d' 6000
Keys 'cmd /c dir{ENTER}'
Keys '^+{UP}'
Shot 4
Keys '^+r'
Keys 'date'
Shot 5
"alive: $(-not $window.HasExited), cpu: $($window.TotalProcessorTime.TotalSeconds), memory: $([int]($window.WorkingSet64 / 1MB)) MB" | Tee-Object look-state.txt
Get-Content look-window.txt
if ($window.HasExited) { exit 1 }
Stop-Process $window
