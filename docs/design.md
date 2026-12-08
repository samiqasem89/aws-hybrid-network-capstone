# Terraform and routing decisions

| Decision | Why I made it | How I checked it |
|---|---|---|
| Separate edge, test-client, and app subnets | The VPN endpoint needed an internet path, and the app needed private reachability. A separate test subnet let me compare two clients under the same routing conditions. | Verified the test-client subnet’s VPC-local route and the work-order server’s placement and lack of public IPv4. |
| Route Dispatch replies through the VPN gateway interface | The app subnet needed a specific return path to the office network. The gateway could then send replies through WireGuard. | Verified the active Dispatch route in the app subnet route table and received HTTP 200 from the office. |
| Enable Linux IPv4 forwarding and disable source/destination checking on the gateway instance | The gateway forwards packets between the tunnel and the app subnet on behalf of other hosts. | Checked the Linux forwarding setting and queried the EC2 source/destination attribute. |
| Restrict application ingress by source | The app allowed HTTP from the Dispatch network and the authorized AWS test client’s security group. | Two EC2 clients on the same subnet got different results when requesting the same destination and port. |
| Enforce the office-side SSH restriction in VyOS | Dispatch needed the work-order page. TCP 22 was outside that requirement. | Allowed HTTP and timed out on TCP 22 from the same workstation. VyOS recorded five drops on the matching rule. |

## Packet path

The Dispatch workstation sends the request to VyOS. WireGuard carries it to the EC2 VPN gateway, which forwards it to the private app. The app subnet’s Dispatch route sends the reply to the gateway interface, and the gateway forwards it through WireGuard back to VyOS and the workstation.

A WireGuard handshake establishes peer connectivity. The HTTP response verifies that the client route, gateway forwarding, app security group, server, and return path work together.
