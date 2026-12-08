# Private application network in Terraform

This standalone portfolio example illustrates two controls from the case study: private subnet routing and application ingress scoped to an authorized client security group. Both subnets use a route table with only the VPC-local route. The app group accepts TCP 443 from the client group, and the client group permits TCP 443 to the app group.

The example provisions network resources only. The original lab used HTTP over WireGuard. This example models an HTTPS rule and contains no instances, web server, or VPN. Runtime testing requires attaching the security groups to workloads.

Run `terraform init -backend=false` and `terraform validate` in this directory to validate the configuration. With AWS credentials, `terraform plan` previews the network resources.
