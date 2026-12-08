# Hybrid AWS Network for an HVAC Service Company

Dispatch staff at a fictional HVAC company needed to reach a private work-order page in AWS. I built a lab that connects a segmented office network to AWS and limits which users can reach the page.

**Stack:** AWS VPC and EC2, Terraform, GNS3, VyOS, WireGuard
**Scope:** WGU capstone portfolio case study using sample work orders

## Architecture

```mermaid
flowchart TD
    subgraph Office["Office network in GNS3"]
        D["Dispatch VLAN"] --> V["VyOS router"]
        F["Field Staff VLAN"] --> V
        S["Shared Services VLAN"] --> V
    end
    subgraph AWS["AWS VPC"]
        G["EC2 VPN gateway · public edge subnet"] --> A["EC2 work-order page · private app subnet"]
        C["Cloud test clients · test subnet"] --> A
    end
    V <-->|WireGuard tunnel| G
```

The office uses two switches linked by an 802.1Q trunk. VyOS routes between departmental VLANs and applies access rules. An EC2 instance in the public edge subnet terminates WireGuard. The work-order server has no public IP, and its subnet has no default internet route. Dedicated cloud test clients let me check AWS security-group behavior independently of the office VPN.

## What I built

- Segmented office traffic into Dispatch, Field Staff, and Shared Services VLANs.
- Defined the VPC, subnets, route tables, EC2 instances, and security groups in Terraform.
- Configured a routed site-to-site WireGuard tunnel between VyOS and an EC2 gateway.
- Restricted work-order page access to Dispatch traffic and an explicitly authorized cloud test client.

## How I checked the design

I separated three questions: Is the tunnel up? Can an authorized client reach the app? Does the app stay unreachable from a restricted client? Each tests a different part of the design. See the [validation matrix and troubleshooting notes](docs/validation.md).

The lab uses a single Availability Zone and one VPN gateway. The work-order page uses HTTP with synthetic data. A production version would need HTTPS, application authentication, monitoring, and a plan for gateway failure.
