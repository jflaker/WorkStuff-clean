#Requires -Version 5.1
<#
.SYNOPSIS
    Triggers Configuration Manager client actions (Machine Policy, Software Updates Evaluation)
    on this PC or on remote PCs.

.DESCRIPTION
    This is the same thing as clicking an action in the Configuration Manager control panel
    applet on the client. It asks the client to start a normal cycle. It does not install
    software, restart the PC, or change client settings. Because it does start client work,
    it supports -WhatIf and -Confirm: -WhatIf lists what would be triggered and triggers
    nothing.

    How it works: it calls the TriggerSchedule method of the SMS_Client class in the
    root\ccm namespace through CIM, with the well-known schedule ID for each cycle.

      MachinePolicy                {00000000-0000-0000-0000-000000000021}  Machine Policy Retrieval & Evaluation
      MachinePolicyEvaluation      {00000000-0000-0000-0000-000000000022}  Machine Policy Evaluation
      SoftwareUpdatesScan          {00000000-0000-0000-0000-000000000113}  Software Updates Scan
      SoftwareUpdatesEvaluation    {00000000-0000-0000-0000-000000000108}  Software Updates Deployment Evaluation
      ApplicationEvaluation        {00000000-0000-0000-0000-000000000121}  Application Deployment Evaluation
      HardwareInventory            {00000000-0000-0000-0000-000000000001}  Hardware Inventory
      SoftwareInventory            {00000000-0000-0000-0000-000000000002}  Software Inventory
      DiscoveryData                {00000000-0000-0000-0000-000000000003}  Discovery Data Collection (heartbeat)

    The default is MachinePolicy and SoftwareUpdatesEvaluation.

    Needs local administrator rights on each target and remote CIM access (WinRM) to it.
    It does not need the Configuration Manager console or the ConfigurationManager module,
    and it does not contact the site server. One failing computer does not stop the rest.
    The cycle starts in the background on the client; this script reports that the request
    was accepted, not that the cycle finished. Watch the client logs
    (PolicyAgent.log, WUAHandler.log, UpdatesDeployment.log) for the result.

    NOT TESTED against a live site. Try -WhatIf first, then one lab PC.

.PARAMETER ComputerName
    One or more target computers. Omit for this PC.

.PARAMETER Cycle
    Which cycles to trigger. Default MachinePolicy and SoftwareUpdatesEvaluation.

.PARAMETER Credential
    Account to use for remote computers. Omit to use your current sign-in.

.EXAMPLE
    .\Invoke-SccmClientCycle.ps1 -WhatIf
.EXAMPLE
    .\Invoke-SccmClientCycle.ps1 -ComputerName PC-104
.EXAMPLE
    .\Invoke-SccmClientCycle.ps1 -ComputerName PC-104,PC-105 -Cycle MachinePolicy,SoftwareUpdatesScan -WhatIf
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(ValueFromPipeline)]
    [string[]]$ComputerName = @($env:COMPUTERNAME),

    [ValidateSet('MachinePolicy', 'MachinePolicyEvaluation', 'SoftwareUpdatesScan', 'SoftwareUpdatesEvaluation',
                 'ApplicationEvaluation', 'HardwareInventory', 'SoftwareInventory', 'DiscoveryData')]
    [string[]]$Cycle = @('MachinePolicy', 'SoftwareUpdatesEvaluation'),

    [pscredential]$Credential
)

begin {
    $scheduleIds = @{
        MachinePolicy             = '{00000000-0000-0000-0000-000000000021}'
        MachinePolicyEvaluation   = '{00000000-0000-0000-0000-000000000022}'
        SoftwareUpdatesScan       = '{00000000-0000-0000-0000-000000000113}'
        SoftwareUpdatesEvaluation = '{00000000-0000-0000-0000-000000000108}'
        ApplicationEvaluation     = '{00000000-0000-0000-0000-000000000121}'
        HardwareInventory         = '{00000000-0000-0000-0000-000000000001}'
        SoftwareInventory         = '{00000000-0000-0000-0000-000000000002}'
        DiscoveryData             = '{00000000-0000-0000-0000-000000000003}'
    }
    $localNames = @($env:COMPUTERNAME, 'localhost', '.')
}

process {
    foreach ($computer in $ComputerName) {
        $session = $null
        try {
            # A CIM session lets -Credential work. For this PC no session is needed.
            if ($localNames -contains $computer -and -not $Credential) {
                $sessionArgs = @{}
            }
            else {
                $newSession = @{ ComputerName = $computer; ErrorAction = 'Stop' }
                if ($Credential) { $newSession['Credential'] = $Credential }
                $session = New-CimSession @newSession
                $sessionArgs = @{ CimSession = $session }
            }

            foreach ($name in $Cycle) {
                $id = $scheduleIds[$name]
                if (-not $PSCmdlet.ShouldProcess($computer, "Trigger $name cycle ($id)")) {
                    [PSCustomObject]@{ ComputerName = $computer; Cycle = $name; ScheduleId = $id; Result = 'Skipped (WhatIf or declined)' }
                    continue
                }
                try {
                    Invoke-CimMethod @sessionArgs -Namespace 'root\ccm' -ClassName 'SMS_Client' `
                        -MethodName 'TriggerSchedule' -Arguments @{ sScheduleID = $id } -ErrorAction Stop | Out-Null
                    [PSCustomObject]@{ ComputerName = $computer; Cycle = $name; ScheduleId = $id; Result = 'Requested' }
                }
                catch {
                    [PSCustomObject]@{ ComputerName = $computer; Cycle = $name; ScheduleId = $id; Result = "Failed: $($_.Exception.Message)" }
                }
            }
        }
        catch {
            Write-Warning "${computer}: $($_.Exception.Message)"
            [PSCustomObject]@{ ComputerName = $computer; Cycle = ($Cycle -join ','); ScheduleId = ''; Result = "Failed: $($_.Exception.Message)" }
        }
        finally {
            if ($session) { Remove-CimSession -CimSession $session -ErrorAction SilentlyContinue }
        }
    }
}
