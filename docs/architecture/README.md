# Architecture notes

## Purpose

Model a basic enterprise domain with a domain controller and one HR workstation. Separate network relationships from directory relationships.

## Network view

| Host | Role | IPv4 address | Prefix | Configured DNS client |
| --- | --- | --- | --- | --- |
| DC01 | Domain controller and DNS server | 10.10.10.10 | /24 | 127.0.0.1 |
| WS01 | Domain member workstation | 10.10.10.20 | /24 | 10.10.10.10 |

Both hosts use the 10.10.10.0/24 lab subnet. The domain controller uses its local DNS service; the workstation uses the controller as its DNS server. Observed configuration does not establish internet isolation or the specific VirtualBox adapter mode.

## Identity view

The domain is `corp.example.test` (NetBIOS: `CORP`). The domain functional level is `Windows2025Domain`, as shown by Get-ADDomain. DC01 is the PDC emulator.

Five departmental OUs contain ten user accounts each. The HR OU also contains the security group `GG_HR_Employees`. The separate Workstations OU appears in Active Directory Users and Computers; workstation OU placement is not asserted.

## HR verification scenario

1. A domain user named hr01 belongs to the HR group.
2. WS01 belongs to the CORP domain.
3. The employee signs in to WS01 using the domain account.
4. Identity and group output show hr01 and GG_HR_Employees.

This demonstrates group membership, not resource-level authorization. No HR file-share access test was performed.

## Diagram

- [PNG illustration](active-directory-topology.png)
- [Editable SVG source](active-directory-topology.svg)

The engineering-manual aesthetic uses consistent line weights, labels and separate views. It is inspired by the requested technical documentation principles; it has not undergone a formal standards-compliance audit.
