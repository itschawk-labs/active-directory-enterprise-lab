# Active Directory enterprise lab

A two-host Windows domain lab that demonstrates centralized identity, domain enrollment, departmental organization, and security group membership.

![Active Directory network and identity architecture](docs/architecture/active-directory-topology.png)

## Project objective

Build and verify a small enterprise identity environment. Model an HR employee who signs in to a domain-joined workstation and receives the correct departmental security group membership.

## Environment

| Component | Configuration |
| --- | --- |
| Hypervisor | Oracle VirtualBox |
| Domain | `corp.example.test` |
| NetBIOS name | `CORP` |
| Domain functional level | `Windows2025Domain` |
| Domain controller | `DC01` |
| Server roles | Active Directory Domain Services (AD DS), DNS |
| Client workstation | `WS01`, Windows 11 Enterprise |
| Lab subnet | `10.10.10.0/24` |
| DC01 IPv4 / DNS client | `10.10.10.10` / `127.0.0.1` |
| WS01 IPv4 / DNS client | `10.10.10.20` / `10.10.10.10` |

## Architecture

The domain controller hosts directory services and DNS. WS01 uses DC01 for DNS and belongs to the domain. The directory contains five departmental organizational units (OUs). Each department contains ten employee accounts.

The HR scenario uses `CORP\hr01`. The employee signs in to WS01. The Windows access token contains the `CORP\GG_HR_Employees` group.

The diagram separates the **network view** from the **identity view**. See [architecture notes](docs/architecture/README.md).

## Verified results

| Verification | Result | Evidence |
| --- | --- | --- |
| Departmental organizational units | Five departments; HR OU contains ten users and its security group | [01](docs/evidence/01-organizational-structure.webp) |
| User provisioning | 50 departmental accounts; ten per department | [02](docs/evidence/02-user-provisioning.webp) |
| HR authentication and group membership | `CORP\hr01` on WS01; `GG_HR_Employees` present in group output | [03](docs/evidence/03-hr-identity.webp) |
| Domain configuration | CORP, Windows2025Domain, DC01 is PDC emulator | [04](docs/evidence/04-domain-configuration.webp) |
| Server roles | AD DS and DNS installed | [05](docs/evidence/05-installed-server-roles.webp) |
| HR group membership | hr01 through hr10 are direct group members | [06](docs/evidence/06-hr-group-members.webp) |
| Workstation enrollment | WS01 belongs to corp.example.test | [07](docs/evidence/07-workstation-domain-membership.webp) |
| WS01 network | Address, prefix, DNS match the design | [08](docs/evidence/08-ws01-network.webp) |
| DC01 network | Address, prefix, DNS match the design | [09](docs/evidence/09-dc01-network.webp) |

Evidence consists of original lab screenshots. The verification scripts below consolidate the commands used to check the environment.

## Reproduce verification

Run the scripts only in the authorized lab. They read configuration and do not make changes.

On DC01 in an elevated Windows PowerShell session:

```powershell
.\scripts\Test-ADLabDomain.ps1
.\scripts\Test-LabNetwork.ps1 -Role DomainController
```

On WS01 in a PowerShell session signed in as `CORP\hr01`:

```powershell
.\scripts\Test-ADLabWorkstation.ps1
.\scripts\Test-LabNetwork.ps1 -Role Workstation
```

See the [verification guide](docs/verification.md) for the prerequisites, expected results, and interpretation. The consolidated scripts are new documentation artifacts; the individual commands have lab screenshot evidence. The complete scripts have not been executed on the lab machines.

## Repository structure

```text
docs/
  architecture/       Network and identity views in PNG and SVG formats
  evidence/           Nine original lab screenshots
  verification.md    Verification procedure and expected results
scripts/              Read-only PowerShell verification scripts
```

## Scope and limitations

- This is a private-address, two-host lab with one domain controller. It is not a production deployment.
- The lab verifies identity, domain enrollment, basic DNS configuration, and HR group membership.
- The evidence does not establish access to a protected HR file share, resource-level authorization, Group Policy enforcement, replication, high availability, or production security hardening.
- The account names and domain are fictional lab identifiers. Credentials and VM images are excluded.
- The diagram uses standards-inspired technical illustration principles. It does not claim formal ASD-STE100, ISO/IEC/IEEE 42010, ISO 14617, or IEC compliance.
