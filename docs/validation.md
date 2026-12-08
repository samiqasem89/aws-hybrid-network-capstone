# Validation and troubleshooting

The table records the expected behavior for each check. It can be used to discuss how the design was evaluated without relying on a screenshot of the final topology.

| Check | Expected result | What it isolates |
|---|---|---|
| Dispatch workstation to Dispatch workstation across the two switches | Reachable | VLAN membership and trunking |
| Dispatch workstation to private work-order page | HTTP response through WireGuard | Tunnel, forwarding, return route, and application access |
| Field Staff workstation to private work-order page | Unreachable | Departmental access policy |
| Authorized cloud client to private work-order page | HTTP response over the VPC | Application security-group allow rule |
| Restricted cloud client to private work-order page | Unreachable | Application security-group enforcement |
| Private application subnet to the public internet | No default internet route | Subnet routing and isolation |

## Troubleshooting a one-way path

During the build, the route back to the office was initially inactive. A WireGuard handshake only shows that the peers can reach each other. For an HTTP request to succeed, the AWS app subnet must also send replies for the Dispatch network to the EC2 gateway. The gateway needs IP forwarding, disabled EC2 source/destination checks, and a route back over the tunnel. Checking the application route table alongside the gateway and peer routes narrows down which part of that return path needs attention.
