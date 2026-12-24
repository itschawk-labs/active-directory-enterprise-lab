<#
.SYNOPSIS
Tests the lab IPv4 address, subnet prefix and configured DNS server.
.DESCRIPTION
Read-only checks. Select DomainController on DC01 or Workstation on WS01.
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)]
    [ValidateSet('DomainController','Workstation')]
    [string]$Role,

    [string]$InterfaceAlias = 'Ethernet'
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

if ($Role -eq 'DomainController') {
    $expectedHost = 'DC01'
    $expectedIp = '10.10.10.10'
    $expectedDns = '127.0.0.1'
} else {
    $expectedHost = 'WS01'
    $expectedIp = '10.10.10.20'
    $expectedDns = '10.10.10.10'
}

try {
    $actualHost = $env:COMPUTERNAME
    Add-Check 'Computer name' $expectedHost $actualHost ($actualHost -eq $expectedHost)
    if ($actualHost -ne $expectedHost) {
        throw "Run the selected role on $expectedHost."
    }

    $addresses = @(Get-NetIPAddress -AddressFamily IPv4 -InterfaceAlias $InterfaceAlias)
    $matching = @($addresses | Where-Object { $_.IPAddress -eq $expectedIp -and $_.PrefixLength -eq 24 })
    $actualAddresses = @($addresses | ForEach-Object { "$($_.IPAddress)/$($_.PrefixLength)" })
    Add-Check 'IPv4 address and prefix' "$expectedIp/24" ($actualAddresses -join ', ') ($matching.Count -eq 1)

    $dns = @(Get-DnsClientServerAddress -AddressFamily IPv4 -InterfaceAlias $InterfaceAlias |
        ForEach-Object { $_.ServerAddresses })
    Add-Check 'Configured IPv4 DNS' $expectedDns ($dns -join ', ') ($dns.Count -eq 1 -and $dns[0] -eq $expectedDns)
}
catch {
    Add-Check 'Execution' 'Commands complete' $_.Exception.Message $false
}

$results | Format-Table -AutoSize -Wrap
if (@($results | Where-Object Result -eq 'FAIL').Count -gt 0) { exit 1 }
exit 0
