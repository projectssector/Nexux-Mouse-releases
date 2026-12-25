# Nexux Mouse for Windows: install, and update later (same command). Windows asks for admin rights.
param([switch]$Uninstall)

# a script block, so a half-downloaded script does nothing and "irm | iex" leaves the session's settings alone
& {
    $ErrorActionPreference = "Stop"
    $ProgressPreference = "SilentlyContinue" # the progress bar makes downloads crawl in Windows PowerShell
    [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12

    function Invoke-Setup($file, $arguments) {
        $p = Start-Process $file $arguments -PassThru
        $null = $p.Handle # without this the exit code is lost
        $p.WaitForExit()  # not -Wait: that also waits for the app the setup starts
        if ($p.ExitCode) { throw "nexux: setup stopped with code $($p.ExitCode)" }
    }

    if ($Uninstall) {
        $key = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\{B7C2E4A1-93D5-4F0B-8E6A-1D4C7A92F3B8}_is1"
        if (-not (Test-Path $key)) { Write-Host "Nexux Mouse is not installed."; return }
        Invoke-Setup (Get-ItemProperty $key).UninstallString.Trim('"') "/SILENT"
        Write-Host "Removed."
        return
    }

    $release = Invoke-RestMethod "https://api.github.com/repos/projectssector/Nexux-Mouse-releases/releases/latest"
    $asset = $release.assets | Where-Object { $_.name -like "NexuxMouse-Setup-*.exe" } | Select-Object -First 1
    if (-not $asset) { throw "nexux: the latest release has no Windows setup" }

    $dir = New-Item -ItemType Directory (Join-Path $env:TEMP "nexux-$([guid]::NewGuid())")
    try {
        $setup = Join-Path $dir $asset.name
        Write-Host "Downloading $($asset.name)..."
        Invoke-WebRequest $asset.browser_download_url -OutFile $setup -UseBasicParsing
        if ($asset.digest -and "sha256:$((Get-FileHash $setup).Hash)" -ne $asset.digest) { throw "nexux: the download is damaged, run this again" }
        Invoke-Setup $setup "/SILENT /SUPPRESSMSGBOXES /NORESTART"
        Write-Host "Installed Nexux Mouse $($release.tag_name)."
    }
    finally { Remove-Item $dir -Recurse -Force -ErrorAction SilentlyContinue }
}
