# DevOps Implementation Guide – TerraLedger

**Project:** Blockchain Land Records  
**Repository:** `manudeep07/Blockchain_landRecords`  
**Cloud Provider:** AWS  
**Region:** `ap-south-1` (Mumbai)

## 1. Project Overview

This project implements a simplified DevOps workflow using GitHub Actions, Terraform, Ansible, Docker and Nagios.

The objective is to automate application testing, provision cloud infrastructure, deploy the application and monitor its availability.

The implementation uses a single Ubuntu EC2 instance to keep infrastructure simple and cost-effective for a college demonstration.

### Tools and Responsibilities

| Tool | Responsibility |
|---|---|
| GitHub Actions | Continuous Integration (CI), automated testing and builds |
| Terraform | Infrastructure provisioning on AWS |
| Ansible | Server configuration and application deployment |
| Docker | Containerization and application services |
| Nagios Core | Application and server monitoring |

## 2. Architecture

```text
                 Developer
                     |
                     | Git Push / Pull Request
                     v
              GitHub Repository
                     |
                     v
              GitHub Actions
                     |
          +----------+----------+
          |          |          |
       Backend    Frontend   Contracts
       Maven      npm/Vite    Hardhat
          |
          +---------- OCR Validation
                     |
                CI Results


       Manual Infrastructure Provisioning
                     |
                     v
                 Terraform
                     |
                     v
                AWS EC2
              (Ubuntu Server)
                     |
                     v
                  Ansible
                     |
          +----------+----------+
          |          |          |
        Docker     Application  Nagios
        Setup      Deployment   Setup
          |          |          |
          +----------+----------+
                     |
              Docker Compose
                     |
       +-------------+-------------+
       |       |       |       |     |
    Frontend Backend MySQL Hardhat IPFS OCR
                     |
                     v
                Nagios Core
                     |
                     v
             Monitoring Dashboard
```

### Deployment Architecture

- One Ubuntu EC2 instance hosts the application containers and Nagios.
- Terraform provisions the EC2 instance and its security group.
- Ansible configures Docker, deploys the application and installs Nagios.
- Docker Compose runs the six application services.
- Nagios monitors the local application frontend.

## 3. Repository Structure

```text
Blockchain_landRecords/
│
├── .github/
│   └── workflows/
│       └── ci.yml
│
├── terraform/
│   ├── providers.tf
│   ├── variables.tf
│   ├── network.tf
│   ├── security.tf
│   ├── compute.tf
│   ├── outputs.tf
│   └── terraform.tfvars.example
│
├── ansible/
│   ├── inventory.ini
│   ├── ansible.cfg
│   ├── site.yml
│   └── roles/
│       ├── docker/
│       ├── app/
│       └── nagios/
│
├── monitoring/
│
├── backend/
├── frontend/
├── contracts/
├── ocr-service/
│
├── docker-compose.yml
├── .gitignore
└── DEVOPS.md
```

*Note: The actual Ansible inventory and Terraform local configuration files should remain local and should not contain secrets in Git.*

## 4. GitHub Actions – Continuous Integration

GitHub Actions automatically executes the CI workflow when code is pushed to the main branch, when a pull request is created, or when manually triggered.

Workflow location:

`.github/workflows/ci.yml`

### CI Jobs

| Job | Technology | Operations |
|---|---|---|
| Backend Build | Java, Maven | Build and test Spring Boot backend |
| Frontend Build | Node.js, npm | Install dependencies, run tests and build React application |
| Smart Contract Tests | Hardhat | Install dependencies and execute contract tests |
| OCR Service Check | Python | Install dependencies, compile and verify application imports |

### Workflow

1. Developer pushes code to GitHub.
2. GitHub Actions starts the workflow.
3. Independent jobs execute on GitHub-hosted runners.
4. Build and test results are generated.
5. The workflow reports success or failure.

GitHub Actions is used only for CI in this implementation. Terraform provisioning and Ansible deployment are executed manually.

No AWS credentials or EC2 SSH private keys are required in GitHub Secrets for this CI-only workflow.

## 5. Terraform – Infrastructure as Code

Terraform provisions the AWS infrastructure using configuration files.

### Terraform Files

| File | Purpose |
|---|---|
| `providers.tf` | Configures the AWS provider and region |
| `variables.tf` | Declares configurable variables |
| `network.tf` | Defines networking configuration |
| `security.tf` | Defines EC2 security group rules |
| `compute.tf` | Creates the EC2 instance |
| `outputs.tf` | Displays useful infrastructure outputs |
| `terraform.tfvars.example` | Provides example variable values |

### Infrastructure

Terraform provisions:

- One Ubuntu EC2 instance.
- One security group.
- Root EBS storage attached to the instance.
- SSH key-pair configuration.
- Public IP output for connecting through SSH and Ansible.

### Security Group Rules

| Port | Service | Access |
|---|---|---|
| 22 | SSH | Administrator's public IP only |
| 80 | Nagios dashboard | Administrator's public IP only |
| 3000 | Application frontend | Public access |

Other application services remain internal and should not be exposed through the security group.

### Running Terraform

Navigate to the Terraform directory:

```bash
cd terraform
```

Create the local variable file:

```bash
cp terraform.tfvars.example terraform.tfvars
```

Update the values in `terraform.tfvars`.

Initialize Terraform:

```bash
terraform init
```

Validate configuration:

```bash
terraform validate
```

Format files:

```bash
terraform fmt
```

Preview infrastructure changes:

```bash
terraform plan
```

Provision infrastructure:

```bash
terraform apply
```

View outputs:

```bash
terraform output
```

Terraform uses local state in this implementation. State files and `terraform.tfvars` must not be committed to Git.

## 6. Ansible – Configuration Management

Ansible configures the EC2 instance and deploys the application.

It uses SSH to connect to the Ubuntu server and execute configuration tasks.

### Ansible Roles

| Role | Responsibility |
|---|---|
| Docker | Installs Docker and Docker Compose and starts the Docker service |
| App | Installs Git, clones the repository, configures environment variables and deploys containers |
| Nagios | Installs Nagios, configures Apache CGI, configures frontend monitoring and starts services |

### Why Ansible Roles?

Roles organize related tasks into reusable components.

Instead of writing every configuration task in one large playbook, each role handles a particular responsibility.

### Ansible Execution

Navigate to the Ansible directory:

```bash
cd ansible
```

Test SSH connectivity:

```bash
ansible -i inventory.ini all -m ping
```

Validate playbook syntax:

```bash
ansible-playbook -i inventory.ini site.yml --syntax-check
```

List the hosts:

```bash
ansible-playbook -i inventory.ini site.yml --list-hosts
```

Execute the playbook:

```bash
ansible-playbook -i inventory.ini site.yml
```

Ansible configures Docker, deploys the application and configures Nagios on the EC2 instance.

## 7. Docker – Application Containerization

Docker is used to package application components into independent containers.

The existing `docker-compose.yml` manages six services:

1. Frontend – React application served through Nginx.
2. Backend – Spring Boot application.
3. MySQL – Relational database.
4. Hardhat – Blockchain development node.
5. IPFS – Distributed document storage.
6. OCR – Python FastAPI service.

### Useful Docker Commands

Check running containers:

```bash
docker ps
```

View all containers:

```bash
docker ps -a
```

View application logs:

```bash
docker compose logs
```

View service status:

```bash
docker compose ps
```

Start services:

```bash
docker compose up -d --build
```

Stop services:

```bash
docker compose down
```

## 8. Nagios – Infrastructure and Application Monitoring

Nagios Core monitors the availability of the deployed application.

It is installed on the same EC2 instance as the application to simplify the infrastructure.

### Nagios Architecture

```text
             Nagios Core
                  |
                  v
           Nagios Scheduler
                  |
                  v
          Monitoring Plugins
                  |
                  v
       Check Land Records Frontend
                  |
                  v
         HTTP Request to Port 3000
                  |
          +-------+-------+
          |               |
        Success         Failure
          |               |
          v               v
         OK            CRITICAL
```

### Nagios Components

| Component | Responsibility |
|---|---|
| Nagios Core | Main monitoring engine |
| Configuration Files | Define hosts, services and commands |
| Plugins | Execute monitoring checks |
| Scheduler | Determines when checks are executed |
| CGI Interface | Displays monitoring information in the web browser |
| Apache | Serves the Nagios web interface |

### Frontend Monitoring

A custom Nagios command checks the local frontend:

```text
define command {
    command_name    check_landrecords_frontend
    command_line    $USER1$/check_http -H 127.0.0.1 -p 3000
}
```

A service definition associates the command with the localhost host.

### Nagios Access

Open the dashboard:

```text
http://EC2_PUBLIC_IP/nagios4/
```

Apache access is restricted to the administrator's public IP.

### Useful Nagios Commands

Check Nagios configuration:

```bash
sudo nagios4 -v /etc/nagios4/nagios.cfg
```

Check service status:

```bash
sudo systemctl status nagios4
```

Restart Nagios:

```bash
sudo systemctl restart nagios4
```

Check Apache:

```bash
sudo systemctl status apache2
```

Validate Apache configuration:

```bash
sudo apache2ctl configtest
```

## 9. End-to-End Implementation Workflow

The complete implementation follows this sequence:

**Step 1 – Source Code Management**

Maintain the project code and DevOps configuration in GitHub.

**Step 2 – Continuous Integration**

GitHub Actions builds and tests the backend, frontend, smart contracts and OCR service.

**Step 3 – Infrastructure Provisioning**

Terraform creates the EC2 instance and security group.

**Step 4 – Server Configuration**

Ansible connects to EC2 using SSH and installs Docker and other required packages.

**Step 5 – Application Deployment**

Ansible clones the repository and starts the application using Docker Compose.

**Step 6 – Monitoring Configuration**

Ansible installs Nagios and configures frontend monitoring.

**Step 7 – Verification**

Check application availability and Nagios monitoring status.

## 10. Security Considerations

- Never commit `.env` files or API keys.
- Never commit AWS credentials.
- Never commit SSH private keys.
- Keep Terraform state files out of Git.
- Restrict SSH access to the administrator's IP.
- Restrict Nagios dashboard access to the administrator's IP.
- Do not expose internal application services unnecessarily.
- Store sensitive application configuration securely on the server.
- Use `.gitignore` to exclude local configuration and generated files.

## 11. Cost Management

This implementation uses a single EC2 instance to reduce infrastructure costs.

The instance should be stopped or destroyed when it is not required for demonstrations.

Before destroying the infrastructure, make sure any required application data has been backed up.

Destroy the Terraform-managed infrastructure:

```bash
cd terraform
terraform destroy
```

Review the destruction plan and confirm when prompted.

## 12. Known Limitations

This is a simplified college demonstration, not a production-grade deployment.

- Single EC2 instance: no high availability.
- Nagios and the application share the same server.
- HTTP is used instead of HTTPS.
- No automated database backup configuration.
- Terraform state is stored locally.
- Terraform and Ansible execution are manual.
- GitHub Actions performs CI but not automated deployment.
- Nagios currently monitors the configured frontend check; additional service checks can be added later.
- The Hardhat development blockchain is not a persistent production blockchain.

## 13. Interview Questions

**1. What is CI/CD?**

Continuous Integration automatically builds and tests code changes. Continuous Delivery or Deployment automates the process of delivering or deploying the application.

**2. Why did you use Terraform?**

Terraform allows infrastructure to be defined as code. It creates and manages cloud resources using declarative configuration files.

**3. Why did you use Ansible?**

Ansible automates server configuration and application deployment. It connects through SSH and executes reusable tasks using YAML playbooks and roles.

**4. What is the difference between Terraform and Ansible?**

Terraform provisions infrastructure such as EC2 instances and security groups. Ansible configures the operating system, installs packages and deploys applications.

**5. What are Ansible roles?**

Roles organize related tasks, variables, handlers and templates into reusable directory structures.

**6. Why did you use Docker Compose?**

Docker Compose makes it easier to define and run multiple interconnected application containers using one YAML configuration.

**7. Why did you use Nagios?**

Nagios monitors application and infrastructure availability and reports the status of configured checks.

**8. How does GitHub Actions work in your project?**

It automatically executes independent CI jobs for the backend, frontend, smart contracts and OCR service whenever code is pushed or a pull request is created.

**9. Why did you use a single EC2 instance?**

The project is a college demonstration. A single instance reduces infrastructure complexity and cost while allowing the application and monitoring system to run together.

**10. What happens when the frontend becomes unavailable?**

Nagios executes the configured HTTP check. If the check fails, the service status changes from OK to CRITICAL and the failure is visible in the Nagios dashboard.

---

**Project Summary**

TerraLedger uses GitHub Actions for continuous integration, Terraform for AWS infrastructure provisioning, Ansible for configuration management and deployment, Docker Compose for application containerization, and Nagios Core for monitoring.

The implementation demonstrates an end-to-end DevOps workflow using automation and Infrastructure as Code while keeping the infrastructure simple and cost-effective.
