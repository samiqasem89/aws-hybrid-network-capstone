# Hybrid AWS Network for an HVAC Service Company

Dispatch staff at a fictional HVAC company needed to reach a private work-order page from the office. I built a segmented office network in GNS3 and connected it to AWS through a routed WireGuard tunnel.

**Stack:** AWS VPC and EC2, Terraform, GNS3, VyOS, WireGuard, Wireshark  
**Scope:** WGU capstone lab using synthetic work orders

## What I verified

| Test | Observed result |
|---|---|
| Office Dispatch workstation → private AWS work-order page over WireGuard | **HTTP 200** |
| Authorized and restricted EC2 clients on the same subnet → same work-order page | **HTTP 200** for the authorized client. The restricted client timed out. |
| Office Dispatch workstation → TCP 22 on the same AWS server | Connection timed out. **VyOS recorded five dropped packets.** |
| Dispatch VLAN broadcast across the office switch trunk | **Nine matching tagged ARP requests** on the trunk and **zero matches** on the Field Staff link. |

[Validation and troubleshooting](docs/validation.md) · [Terraform and routing decisions](docs/design.md) · [Standalone Terraform example](examples/private-app-network/)

## Lab screenshots

**Dispatch → private AWS page over WireGuard**  
![Dispatch receives HTTP 200 from the private work-order server](docs/evidence/dispatch-http-200.jpg)

**Restricted EC2 client → same private AWS page**  
![Restricted EC2 client times out connecting to the work-order server](docs/evidence/restricted-client-timeout.jpg)

## Architecture

```mermaid
flowchart TD
    subgraph Office["GNS3 office"]
        D["Dispatch VLAN"] --> V["VyOS router"]
        F["Field Staff VLAN"] --> V
        S["Shared Services VLAN"] --> V
    end
    subgraph AWS["AWS VPC"]
        G["EC2 VPN gateway · public edge subnet"] --> A["Work-order server · private app subnet"]
        C["Authorized EC2 test client"] --> A
        R["Restricted EC2 test client"] -. blocked .-> A
    end
    V <-->|WireGuard| G
```

Two office switches carry Dispatch traffic over an 802.1Q trunk. VyOS routes between VLANs and enforces office access rules. Terraform defines the AWS subnets, route tables, EC2 instances, and security groups. The application server has no public IP or default internet route. The AWS test clients check security-group behavior independently of the WireGuard tunnel.

The lab uses one Availability Zone and one VPN gateway. The work-order page serves sample data over HTTP. For production, I would add HTTPS, application authentication, monitoring, and a gateway failover design.
