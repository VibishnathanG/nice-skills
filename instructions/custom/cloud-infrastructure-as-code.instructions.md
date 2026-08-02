# Cloud & Infrastructure-as-Code (IaC) Instructions

## IaC Directives
- **Module Structure**: Separate Terraform/OpenTofu/Bicep code into distinct `main.tf`, `variables.tf`, `outputs.tf`, and `versions.tf`.
- **Remote State Management**: Always configure encrypted remote state backends with state locking (AWS S3 + DynamoDB, Azure Blob Storage, GCP GCS).
- **Resource Tagging**: Mandatory tagging schema on all provisioned cloud resources: `Environment`, `Project`, `Owner`, `ManagedBy=Terraform`.
- **Network Isolation**: No public IP assignment on worker nodes or database instances unless behind an explicit API Gateway or Load Balancer.
