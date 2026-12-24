<#
.SYNOPSIS
Tests the expected configuration of the Active Directory domain controller.
.DESCRIPTION
Read-only checks for domain configuration, server roles, departmental
account counts and direct HR group membership. Run on DC01 as administrator.
#>
[CmdletBinding()]
param(
    [string]$ExpectedHost = 'DC01',
    [string]$DomainName = 'corp.example.test',
    [string]$NetBIOSName = 'CORP',
    [string]$DomainMode = 'Windows2025Domain',
    [string[]]$Departments = @('HR','Finance','Engineering','Operations','IT'),
    [int]$UsersPerDepartment = 10,
    [string]$HrGroup = 'GG_HR_Employees'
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
    $actualHost = $env:COMPUTERNAME
    Add-Check 'Computer name' $ExpectedHost $actualHost ($actualHost -eq $ExpectedHost)
    if ($actualHost -ne $ExpectedHost) {
        throw "Run this script on $ExpectedHost."
    }

    Import-Module ActiveDirectory
    Import-Module ServerManager

    $domain = Get-ADDomain -Identity $DomainName
    Add-Check 'DNS domain' $DomainName $domain.DNSRoot ($domain.DNSRoot -eq $DomainName)
    Add-Check 'NetBIOS name' $NetBIOSName $domain.NetBIOSName ($domain.NetBIOSName -eq $NetBIOSName)
    Add-Check 'Domain mode' $DomainMode ([string]$domain.DomainMode) ([string]$domain.DomainMode -eq $DomainMode)
    $expectedPdc = "$ExpectedHost.$DomainName"
    Add-Check 'PDC emulator' $expectedPdc $domain.PDCEmulator ($domain.PDCEmulator -eq $expectedPdc)

    foreach ($role in Get-WindowsFeature -Name AD-Domain-Services,DNS) {
        Add-Check "Role: $($role.Name)" 'Installed' ([string]$role.InstallState) ($role.InstallState -eq 'Installed')
    }

    foreach ($department in $Departments) {
        $ou = "OU=$department,$($domain.DistinguishedName)"
        $users = @(Get-ADUser -Filter * -SearchBase $ou -SearchScope OneLevel)
        $enabled = @($users | Where-Object { $_.Enabled })
        Add-Check "$department total accounts" "$UsersPerDepartment" "$($users.Count)" ($users.Count -eq $UsersPerDepartment)
        Add-Check "$department enabled accounts" "$UsersPerDepartment" "$($enabled.Count)" ($enabled.Count -eq $UsersPerDepartment)
    }

    $group = Get-ADGroup -Identity $HrGroup
    Add-Check 'HR group category' 'Security' ([string]$group.GroupCategory) ($group.GroupCategory -eq 'Security')
    $members = @(Get-ADGroupMember -Identity $HrGroup)
    $memberNames = @($members | ForEach-Object { $_.SamAccountName })
    $expectedNames = @(1..$UsersPerDepartment | ForEach-Object { 'hr{0:D2}' -f $_ })
    $difference = @(Compare-Object -ReferenceObject $expectedNames -DifferenceObject $memberNames)
    Add-Check 'HR direct members' ($expectedNames -join ', ') ($memberNames -join ', ') ($difference.Count -eq 0)
}
catch {
    Add-Check 'Execution' 'Commands complete' $_.Exception.Message $false
}

$results | Format-Table -AutoSize -Wrap
if (@($results | Where-Object Result -eq 'FAIL').Count -gt 0) { exit 1 }
exit 0
