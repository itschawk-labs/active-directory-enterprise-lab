# Verification guide

## Prerequisites

1. Start DC01 and WS01 in the existing lab.
2. Confirm that the configured domain, computer names, and network adapter alias match the script parameters.
3. Run Windows PowerShell on the correct host. On DC01, use an elevated session and the installed ActiveDirectory and ServerManager modules.
4. On WS01, sign in as CORP\hr01. Use a normal PowerShell window.

These scripts read configuration only. They do not provision accounts, install services, reset passwords, change DNS or join a domain. No credentials are required as script parameters.

## Run the verification

| Host | Script | Checks |
| --- | --- | --- |
| DC01 | `Test-ADLabDomain.ps1` | Domain information, installed roles, five OU account counts, enabled account counts, HR group members |
| WS01 | `Test-ADLabWorkstation.ps1` | Computer name, domain membership, current account, HR group in access token |
| Both | `Test-LabNetwork.ps1` | Hostname, IPv4 address, prefix length, IPv4 DNS server |

From the repository root, use the commands in the [README](../README.md). Each script emits PASS or FAIL records and exits with code 1 if a check fails.

## Evidence index

| File | Check |
| --- | --- |
| [01-organizational-structure.webp](evidence/01-organizational-structure.webp) | Departmental OUs and HR accounts |
| [02-user-provisioning.webp](evidence/02-user-provisioning.webp) | Five departments, ten users each |
| [03-hr-identity.webp](evidence/03-hr-identity.webp) | WS01, CORP\hr01 and group membership |
| [04-domain-configuration.webp](evidence/04-domain-configuration.webp) | Domain and functional level |
| [05-installed-server-roles.webp](evidence/05-installed-server-roles.webp) | AD DS and DNS installed |
| [06-hr-group-members.webp](evidence/06-hr-group-members.webp) | Ten direct HR group members |
| [07-workstation-domain-membership.webp](evidence/07-workstation-domain-membership.webp) | WS01 is a domain member |
| [08-ws01-network.webp](evidence/08-ws01-network.webp) | WS01 network settings |
| [09-dc01-network.webp](evidence/09-dc01-network.webp) | DC01 network settings |

The evidence was captured in the lab on 23 December 2026. The consolidated scripts were prepared after the evidence collection and must be run in the lab to validate their execution.

## Interpret results

A PASS means the observed value matches the specific expected lab value. A FAIL means the observation differs or the command cannot complete. Review a failure on the indicated host; do not automatically change its configuration.

The enabled-account check is intentionally separate from total account count. The retaken user-count screenshot verifies total counts only. Earlier lab evidence recorded ten enabled accounts per department; run the script to verify their current enabled state.
