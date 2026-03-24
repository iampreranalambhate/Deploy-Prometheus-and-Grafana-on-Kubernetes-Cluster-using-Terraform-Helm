#  Deploy Prometheus and Grafana on Kubernetes Cluster using Terraform & Helm

This project demonstrates how to set up a complete **monitoring and visualization stack** — Prometheus and Grafana — on a Kubernetes cluster using **Infrastructure as Code (IaC)** tools: **Terraform** and **Helm**.

The goal of this project was to automate the deployment of monitoring tools using Terraform's Helm provider, enabling repeatable, declarative, and version-controlled infrastructure provisioning.



##  Architecture

```
User / Developer
      ↓
Terraform (IaC - Helm Provider)
      ↓
Kubernetes Cluster (Minikube on EC2)
      ↓
Helm Charts Deployed
      ↓
-----------------------------------------------------------------------
|                                               |
Prometheus (monitoring namespace)     Grafana (monitoring namespace)
(Metrics Collection + Alerting)       (Visualization + Dashboards)
-----------------------------------------------------------------------
      ↑
Node Exporter / Kube-State-Metrics
(Cluster Metrics Scraped)
```

![architecture diagram](images/architecture_dia.png)

Terraform provisions infrastructure → Helm deploys monitoring tools → Prometheus collects metrics → Grafana visualizes them.

##  Tools & Technologies Used

| Tool / Service     | Purpose                                                       |
|--------------------|---------------------------------------------------------------|
| Terraform          | IaC tool to provision Helm releases declaratively             |
| Helm               | Kubernetes package manager for deploying Prometheus & Grafana |
| Minikube           | Local Kubernetes cluster (on EC2 Ubuntu instance)             |
| Prometheus         | Open-source metrics collection and alerting system            |
| Grafana            | Metrics visualization and dashboard platform                  |
| Amazon EC2         | Cloud VM hosting the Minikube Kubernetes cluster              |
| kubectl            | CLI to interact with the Kubernetes cluster                   |



##  Project Implementation

### 1️. EC2 Instance Setup

An EC2 instance named **Prometheus-&-Grafana** was launched to host the Minikube Kubernetes cluster and run the entire monitoring stack.

**AWS Security Group — Inbound Rules:**

| Port | Protocol | Purpose           |
|------|----------|-------------------|
| 22   | TCP      | SSH Access        |
| 3000 | TCP      | Grafana UI        |
| 9090 | TCP      | Prometheus UI     |

![EC2 Instance Created](images/instance%20created.png)

---

### 2️. Install Docker

Docker was installed and enabled on the EC2 Ubuntu instance to serve as the driver for Minikube.

```bash
sudo apt update -y
sudo apt install -y docker.io
sudo systemctl start docker
sudo systemctl enable docker
sudo usermod -aG docker $USER
newgrp docker
docker ps
```

---

### 3️. Install Minikube

Minikube was installed and the Kubernetes cluster was started using the Docker driver.

```bash
curl -LO https://storage.googleapis.com/minikube/releases/latest/minikube-linux-amd64
sudo install minikube-linux-amd64 /usr/local/bin/minikube
minikube start --driver=docker
kubectl get nodes
```

**Cluster Details:**
- Minikube version: `v1.38.1`
- Kubernetes version: `v1.35.1`
- Driver: Docker (`29.2.1`)
- Default namespace: `default`

![Minikube Start](images/minikube-start.png)

---

### 4️. Install kubectl

```bash
curl -LO https://storage.googleapis.com/kubernetes-release/release/$(curl -s https://storage.googleapis.com/kubernetes-release/release/stable.txt)/bin/linux/amd64/kubectl
chmod +x kubectl
sudo mv kubectl /usr/local/bin/
```

---

### 5️. Install Terraform

Terraform v1.6.6 was installed on the EC2 instance.

```bash
wget https://releases.hashicorp.com/terraform/1.6.6/terraform_1.6.6_linux_amd64.zip
unzip terraform_1.6.6_linux_amd64.zip
sudo mv terraform /usr/local/bin/
terraform -v
```

![Terraform Version](images/terraform-v.png)

---

### 6️. Install Helm & Add Repositories

Helm was installed via the official install script. The Prometheus Community and Grafana chart repositories were added and updated.

```bash
curl https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-3 | bash
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm repo add grafana https://grafana.github.io/helm-charts
helm repo update
```

**Output:** Both repositories added and updated successfully — *Happy Helming!*

![Helm Installation and Repo Setup](images/helm.png)

---

### 7️. Project File Structure

The Terraform project directory contains four configuration files.

**Project file structure:**
```
prometheus-grafana-terraform/
├── main.tf
├── outputs.tf
├── provider.tf
└── versions.tf
```

![Project Tree Structure](images/tree-structure.png)

---

### 8️. Terraform Init, Validate & Apply

Terraform was initialized to download the required providers, configuration was validated, and the full monitoring stack was deployed with a single apply command.

```bash
terraform init
terraform validate
terraform plan
terraform apply -auto-approve
```

**Providers installed:**
- `hashicorp/kubernetes` v3.0.1 
- `hashicorp/helm` v3.1.1 

![Terraform Init](images/terraform-init.png)

![Terraform Validate](images/terraform-validate.png)

---

### 9️. Namespace Verification

After Terraform applied the Helm releases, the `monitoring` namespace was created successfully alongside the default Kubernetes system namespaces.

```bash
kubectl get ns
```

![kubectl get ns](images/kubectl-get-ns.png)

---

### 10. Running Pods in Monitoring Namespace

All Prometheus and Grafana pods are running successfully in the `monitoring` namespace.

```bash
kubectl get pods -n monitoring -w
```

![kubectl get pods -n monitoring](images/kubectl-get-pords-monitoring.png)

---

### 11. Services in Monitoring Namespace

All services were deployed. Grafana was exposed via a **LoadBalancer**, and other services run as ClusterIP.

```bash
kubectl get svc -n monitoring
```

![kubectl get svc -n monitoring](images/kubectl-get-svc-monitoring.png)

---

### 12. Port Forwarding

Since Minikube runs locally on EC2, port-forwarding was used to expose both Grafana and Prometheus on the EC2 public IP.

**Grafana (port 3000):**
```bash
kubectl port-forward -n monitoring svc/grafana --address 0.0.0.0 3000:80
```

![Port Forward Grafana 3000](images/port-forward-3000-80.png) 

**Prometheus (port 9090):**
```bash
kubectl port-forward -n monitoring svc/prometheus-server --address 0.0.0.0 9090:80
```

![Port Forward Prometheus 9090](images/port-forward-9090-80.png)

---

### 13. Prometheus Dashboard

Prometheus UI was accessible at `http://54.176.131.166:9090`. The Query interface confirmed the Prometheus server was running and ready to accept PromQL queries.

![Prometheus Dashboard](images/promethues-dashboard.png)

---

### 14. Grafana — Login & Add Prometheus Data Source

Grafana UI was accessible at `http://54.176.131.166:3000`. The admin password was retrieved using:

```bash
kubectl get secret -n monitoring grafana -o jsonpath="{.data.admin-password}" | base64 --decode
```

Login was performed with **Username:** `admin` and the decoded password. Grafana version **v12.3.1** was confirmed at the bottom of the login page.

![Grafana Login Page](images/grafana-login.png)

After logging in, the Grafana Home Dashboard was accessible and ready for configuration.

![Grafana Home Dashboard](images/grafana-dashboard.png)

A new Prometheus data source was added via **Connections → Add new connection → Prometheus** with the internal cluster URL:

```
http://prometheus-server.monitoring.svc.cluster.local
```

![Add New Connection - Prometheus in Grafana](images/add-new-commection(promethues)-in-grafana.png)

The Prometheus data source was configured and tested successfully — **"Successfully queried the Prometheus API."**

![Prometheus Added as Data Source in Grafana](images/added-promethues-in-grafana.png)

---

### 15. Final Output — Grafana Dashboard

The **Node Exporter Full** dashboard (ID: `3662`) was imported via **+ → Import → ID: 3662 → Select Prometheus → Import**. Live cluster metrics for the Minikube node were visualized.

**Dashboard highlights:**
- **Node:** `minikube` | **Instance:** `192.168.49.2:9100`
- CPU Busy: **9.5%** | System Load: **5.0%** | RAM Usage: **38.7%**
- CPU Cores: **2** | RAM Total: **4 GiB** | Uptime: **2.8 hours**

![Final Output - Grafana Node Exporter Dashboard](images/final-output-successfully-done.png)

---

### 16. Destroy Resources

To tear down the entire monitoring stack and Minikube cluster:

```bash
terraform destroy -auto-approve
minikube delete
```



##  Configuration Parameters

| Parameter              | Value / Description                                       |
|------------------------|-----------------------------------------------------------|
| Kubernetes Cluster     | Minikube (Docker driver) on EC2 Ubuntu 24.04              |
| Terraform Version      | v1.6.6                                                    |
| Helm Version           | v3.20.1                                                   |
| Prometheus Chart Repo  | `prometheus-community/prometheus`                         |
| Grafana Chart Repo     | `grafana/grafana`                                         |
| Namespace              | `monitoring`                                              |
| Grafana Access Port    | 3000 (via port-forward)                                   |
| Prometheus Access Port | 9090 (via port-forward)                                   |
| EC2 Public IP          | `54.176.131.166`                                          |



##  Benefits of Using Terraform and Helm Together

| Benefit                     | Description                                                                 |
|-----------------------------|-----------------------------------------------------------------------------|
| Declarative Infrastructure  | All Helm releases defined as code — version controlled and reproducible     |
| Single Source of Truth      | One `terraform apply` deploys the entire monitoring stack                   |
| Dependency Management       | Terraform manages namespace creation before Helm chart deployment           |
| Easy Rollback               | `terraform destroy` cleanly removes all resources                           |
| Reusability                 | Same Terraform code can target EKS, AKS, GKE with minimal changes          |
| Helm Chart Flexibility      | `set` blocks allow customizing chart values without forking charts          |



##  Challenges & Fixes

| Challenge                                         | Fix Applied                                                           |
|---------------------------------------------------|-----------------------------------------------------------------------|
| Memory warning during Minikube start              | Accepted warning; EC2 instance had limited memory (3.8 GiB)          |
| Grafana LoadBalancer stuck in `<pending>` state   | Used `kubectl port-forward` as an alternative to access the UI        |
| Terraform version slightly outdated               | Used v1.6.6; noted v1.14.7 available for future upgrade               |
| Prometheus data source URL configuration          | Used internal cluster service URL for the Prometheus endpoint          |
| Port-forwarding binding to all interfaces         | Used `--address 0.0.0.0` to expose service on EC2 public IP           |



##  Conclusion

This project successfully demonstrated a **complete Kubernetes monitoring stack** deployed using IaC principles:

- **Terraform** with the Helm provider was used to deploy both Prometheus and Grafana declaratively, ensuring reproducibility and version control.
- **Helm charts** from the official `prometheus-community` and `grafana` repositories were used for production-ready deployments.
- **Prometheus** was verified via its web UI and confirmed scraping Kubernetes cluster metrics including node exporter data.
- **Grafana** was configured with Prometheus as a data source and the **Node Exporter Full** dashboard displayed live CPU, memory, and system metrics from the Minikube cluster.

This hands-on project builds practical skills in **cloud-native monitoring**, **Infrastructure as Code**, **Helm chart management**, and **Kubernetes observability**.



##  Author

**Prerana Lambhate**  
Cloud & DevOps Learner

📧 Email: preranalambhate@gmail.com  
🔗 LinkedIn: https://in.linkedin.com/in/prerana-lambhate-    
🌐 Portfolio: https://www.techprerana.cloud  
✍️ Medium: https://medium.com/@preranalambhate