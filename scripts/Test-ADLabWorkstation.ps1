<#
.SYNOPSIS
Tests domain membership and HR user identity on WS01.
.DESCRIPTION
Read-only checks. Run normally on WS01 while signed in as CORP\hr01.
#>
[CmdletBinding()]
param(
    [string]$ExpectedHost = 'WS01',
    [string]$DomainName = 'corp.example.test',
    [string]$ExpectedUser = 'CORP\hr01',
    [string]$ExpectedGroup = 'CORP\GG_HR_Employees'
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$results = [System.Collections.Generic.List[object]]::new()

function Add-Check {
    param([string]$Check, [string]$Expected, [string]$Actual, [bool]$Passed)
    $status = if ($Passed) { 'PASS' } else { 'FAIL' }
    $results.Add([pscustomobject]@{
        Check = $Check
        Expected = $Expected
        Actual = $Actual
        Result = $status
    })
}

try {
    $computer = Get-CimInstance -ClassName Win32_ComputerSystem
    Add-Check 'Computer name' $ExpectedHost $computer.Name ($computer.Name -eq $ExpectedHost)
    Add-Check 'Domain' $DomainName $computer.Domain ($computer.Domain -eq $DomainName)
    Add-Check 'Domain member' 'True' ([string]$computer.PartOfDomain) ([bool]$computer.PartOfDomain)

    $identity = [System.Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = [System.Security.Principal.WindowsPrincipal]::new($identity)
    Add-Check 'Current identity' $ExpectedUser $identity.Name ($identity.Name -eq $ExpectedUser)
    $hasGroup = $principal.IsInRole($ExpectedGroup)
    Add-Check 'Expected security group' $ExpectedGroup "Present: $hasGroup" $hasGroup
}
catch {
    Add-Check 'Execution' 'Commands complete' $_.Exception.Message $false
}

$results | Format-Table -AutoSize -Wrap
if (@($results | Where-Object Result -eq 'FAIL').Count -gt 0) { exit 1 }
exit 0
