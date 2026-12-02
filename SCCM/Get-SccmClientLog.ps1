#Requires -Version 5.1
<#
.SYNOPSIS
    Copies Configuration Manager client logs (AppEnforce.log, execmgr.log) from a PC.

.DESCRIPTION
    Copies the client logs you name from the target PC's CCM log folder, over the C$ admin
    share, into a new folder on your PC:

      Documents\SCCMLogs\<ComputerName>_<timestamp>\

    The default logs are the two that explain most application deployment problems:

      AppEnforce.log   what the client ran for an application install, and the exit code
      execmgr.log      the execution manager: program and application start, wait, and result

    Use -LogName for others (for example AppDiscovery, AppIntentEval, PolicyAgent,
    UpdatesDeployment, WUAHandler). Names are file names without .log. Names with path
    characters are rejected. With -IncludeRolledOver the matching .lo_ files are copied too;
    the client rolls a log over to .lo_ when it reaches its size limit.

    -Tail <n> also prints the last n lines of each copied log on screen.

    Nothing on the target is changed: files are only read. The copy goes to your PC, so
    it supports -WhatIf (lists what would be copied, copies nothing). Needs local
    administrator rights on the target, and the C$ share reachable. If the client was
    installed to a different folder, pass -LogFolder. This script does not need the
    Configuration Manager console or the ConfigurationManager module.

    The logs can contain user names, computer names, and file paths. Leave them out of git.

    NOT TESTED against a live site. Try -WhatIf first, then one lab PC.

.PARAMETER ComputerName
    One or more target computers. Omit for this PC.

.PARAMETER LogName
    Log names without .log. Default AppEnforce and execmgr.

.PARAMETER LogFolder
    Log folder on the target, relative to the drive root. Default Windows\CCM\Logs.

.PARAMETER Drive
    Admin share of the drive the client is installed on. Default C$.

.PARAMETER IncludeRolledOver
    Also copy the .lo_ rollover files.

.PARAMETER Tail
    Show the last n lines of each copied log. Default 0 (none).

.PARAMETER OutputFolder
    Where the per-computer folders go. Defaults to Documents\SCCMLogs.

.EXAMPLE
    .\Get-SccmClientLog.ps1 -ComputerName PC-104 -WhatIf
.EXAMPLE
    .\Get-SccmClientLog.ps1 -ComputerName PC-104 -Tail 40
.EXAMPLE
    .\Get-SccmClientLog.ps1 -ComputerName PC-104,PC-105 -LogName AppEnforce,execmgr,AppDiscovery -IncludeRolledOver
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(ValueFromPipeline)]
    [string[]]$ComputerName = @($env:COMPUTERNAME),

    [ValidatePattern('^[A-Za-z0-9_.\-]+$')]
    [string[]]$LogName = @('AppEnforce', 'execmgr'),

    [string]$LogFolder = 'Windows\CCM\Logs',

    [ValidatePattern('^[A-Za-z]\$$')]
    [string]$Drive = 'C$',

    [switch]$IncludeRolledOver,

    [ValidateRange(0, 10000)]
    [int]$Tail = 0,

    [string]$OutputFolder = (Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'SCCMLogs')
)

begin {
    $stamp = Get-Date -Format 'yyyyMMdd_HHmmss'
}

process {
    foreach ($computer in $ComputerName) {
        $source = "\\$computer\$Drive\$LogFolder"
        if (-not (Test-Path -Path $source)) {
            Write-Warning "${computer}: cannot reach $source (offline, no admin rights, or the client logs are elsewhere)."
            continue
        }

        $files = foreach ($name in $LogName) {
            $patterns = @("$name.log")
            if ($IncludeRolledOver) { $patterns += "$name-*.lo_"; $patterns += "$name.lo_" }
            foreach ($pattern in $patterns) {
                Get-ChildItem -Path $source -Filter $pattern -File -ErrorAction SilentlyContinue
            }
        }
        $files = @($files)

        if ($files.Count -eq 0) {
            Write-Warning "${computer}: none of the requested logs were found in $source."
            continue
        }

        $target = Join-Path $OutputFolder "${computer}_$stamp"
        if ($PSCmdlet.ShouldProcess($computer, "Copy $($files.Count) log file(s) to $target")) {
            if (-not (Test-Path $target)) { New-Item -Path $target -ItemType Directory -Force | Out-Null }
            foreach ($f in $files) {
                try {
                    Copy-Item -Path $f.FullName -Destination $target -ErrorAction Stop
                    Write-Host "${computer}: copied $($f.Name) ($([math]::Round($f.Length / 1KB)) KB, last written $($f.LastWriteTime))"

                    if ($Tail -gt 0 -and $f.Extension -eq '.log') {
                        Write-Host "---- last $Tail lines of $($f.Name) ----" -ForegroundColor Cyan
                        Get-Content -Path (Join-Path $target $f.Name) -Tail $Tail
                    }
                }
                catch {
                    Write-Warning "${computer}: could not copy $($f.Name): $($_.Exception.Message)"
                }
            }
            Write-Host "Logs for $computer are in $target" -ForegroundColor Green
        }
    }
}
