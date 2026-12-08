# Validation and troubleshooting

These are summarized observations from my December 6, 2026 lab run. The checks use a fictional workload. I recorded the source, destination, and outcome to distinguish routing, service availability, and access enforcement.

| Source | Destination or control | Expected | Observed |
|---|---|---|---|
| Dispatch workstation | Dispatch workstation on the second office switch | Ping crosses the VLAN trunk | Five replies |
| Dispatch workstation | ARP broadcast on switch trunk and Field Staff link | Tagged on the trunk, isolated from Field Staff | Nine VLAN 10 matches on trunk, zero on Field Staff link |
| Field Staff workstation | Office shared-services web page | Web access is blocked after the VyOS rule is applied | HTTP 200 before the rule, timeout after it. Dispatch still returned HTTP 200. |
| Authorized EC2 client | Private AWS work-order page, TCP 80 | Allowed by app security group | HTTP 200 |
| Restricted EC2 client on the same subnet | Same AWS host and TCP port | Blocked by app security group | Connection timed out with a five-second timeout |
| Office Dispatch workstation | Private AWS work-order page over WireGuard, TCP 80 | End-to-end application access | HTTP 200. Gateway showed a recent handshake and traffic in both directions. |
| Same Dispatch workstation | Same AWS host, TCP 22 | Blocked by VyOS | Connection timed out. The matching rule recorded five drops. |
| Work-order EC2 instance | Public addressing and app subnet routing | Private address and no default internet route | EC2 details showed no public IPv4 address. The app route table had no default internet route in the Terraform configuration. |

## Troubleshooting the VPN return path

- **Symptom.** The AWS route back to Dispatch initially showed as inactive during the build.
- **Isolation.** I checked the WireGuard handshake separately from the routed path. I verified IPv4 forwarding on the Linux gateway and confirmed that EC2 source/destination checking was disabled for that instance.
- **Final configuration.** The application subnet showed an active route for the Dispatch network via the VPN gateway’s network interface. That route gives the server a path for its replies.
- **End-to-end result.** I verified that the Dispatch client selected VyOS as its next hop, then requested the private work-order page. It returned HTTP 200. The report captures the final checks and successful request.
