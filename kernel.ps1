# ============================================
# PowerShell Kernel Shell (ps2exe compatible)
# ============================================

Set-StrictMode -Off
$ErrorActionPreference = "SilentlyContinue"

# ---- Kernel State ----
$Kernel = @{
    Running = $true
    Version = "0.3.0"
    BootTime = Get-Date
}

# ---- Kernel Logger ----
function klog {
    param([string]$Message)
    $ts = (Get-Date).ToString("HH:mm:ss")
    Write-Host "[ $ts ] kernel: $Message"
}

# ---- Help ----
function Show-Help {
@"
Built-in commands:
  wine <program> [args]   Run Windows program
  cd <dir>               Change directory
  mkdir <dir>            Create directory
  ls                     List files
  pwd                    Show current path
  clear                  Clear screen
  help                   Show help
  exit                   Exit shell

Examples:
  wine notepad.exe
  wine explorer.exe
"@
}

# ---- Wine Runner ----
function wine {
    param(
        [string[]]$Args
    )

    if (-not $Args -or $Args[0] -eq "help") {
        Show-Help
        return
    }

    $exe  = $Args[0]
    $rest = $Args[1..($Args.Length - 1)]

    klog "wine exec: $exe"
    Start-Process -FilePath $exe -ArgumentList $rest
}

# ---- Linux-like Commands ----
function ls { Get-ChildItem }
function pwd { Get-Location }

# ---- Dispatcher ----
function Dispatch-Command {
    param([string]$Line)

    $parts = $Line -split ' '
    $cmd   = $parts[0]
    $args  = if ($parts.Length -gt 1) { $parts[1..($parts.Length - 1)] } else { @() }

    switch ($cmd) {
        "wine"  { wine $args }
        "cd"    { Set-Location ($args -join ' ') }
        "mkdir" { New-Item -ItemType Directory -Path ($args -join ' ') | Out-Null }
        "ls"    { ls }
        "pwd"   { pwd }
        "clear" { Clear-Host }
        "help"  { Show-Help }
        "exit"  { 
            klog "system halted"
            $Kernel.Running = $false 
        }
        default {
            klog "command not found: $cmd"
        }
    }
}

# ---- Boot ----
Clear-Host
klog "Booting PowerShell Kernel Shell v$($Kernel.Version)"
klog "Boot time: $($Kernel.BootTime)"

# ---- Main Loop ----
while ($Kernel.Running) {
    $prompt = "kernel:$((Get-Location).Path)$ "
    $input = Read-Host $prompt
    if ($input.Trim().Length -gt 0) {
        Dispatch-Command $input
    }
}
