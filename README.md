# Terraform AWS EC2 Deployment

This repository contains Terraform code to deploy a VPC, subnet, security group, network interface, Elastic IP, and an Ubuntu EC2 instance with Apache installed.

## Prerequisites
- Terraform installed
- AWS account and credentials
- SSH key pair for EC2 access

## Steps to Deploy

1. **Clone the repository**
   ```sh
   git clone https://github.com/<your-username>/<your-repo>.git
   cd <your-repo>
   ```

2. **Configure AWS Credentials**
   - Set your AWS credentials in `main.tf` or use environment variables:
     ```sh
     export AWS_ACCESS_KEY_ID=your-access-key
     export AWS_SECRET_ACCESS_KEY=your-secret-key
     ```

3. **Initialize Terraform**
   ```sh
   terraform init
   ```

4. **Review and Apply the Terraform Plan**
   ```sh
   terraform plan
   terraform apply
   ```
   - Type `yes` to confirm.

5. **Access your EC2 instance**
   - Use the public IP output by Terraform.
   - SSH: `ssh -i first-key.pem ubuntu@<public-ip>`
   - Web: Visit `http://<public-ip>` in your browser.

## Notes
- Store your private key (`first-key.pem`) securely and do not commit it to GitHub.
- Remove your AWS credentials from `main.tf` before pushing to GitHub for security.

## License
MIT
