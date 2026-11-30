# Terraform — infraestructura GCP

Terraform administra los recursos GCP del entorno Kambista Cloud Engineer.

## Recursos

- VPC vpc002, subnet subnet002, Cloud Router router002 y Cloud NAT nat002.
- GKE Autopilot regional gke002, nodos privados y Gateway API.
- Artifact Registry registry002.
- Workload Identity Federation para GitHub Actions y cuenta sa-deployer002.
- Secret Manager secret002 y permisos para el ServiceAccount quotes/quotes-api.
- Cloud Monitoring: dashboard, alerta de reinicios y canal email-alerts002.
- IP global ip002, certificado cert002 y política Cloud Armor armor002.
- PSC consumidor psc002-endpoint para MongoDB Atlas.

MongoDB Atlas es externo a Terraform. El URI se carga como versión de Secret Manager desde un archivo protegido.

## Estructura

~~~text
terraform/
├── versions.tf
├── providers.tf
├── main.tf
├── variables.tf
├── outputs.tf
├── terraform.tfvars.example
└── modules/
    ├── networking/
    ├── gke-autopilot/
    ├── artifact-registry/
    ├── identity-security/
    ├── monitoring/
    └── public-edge/
~~~

## Configuración

~~~bash
gcloud config set project manlab01
cp terraform/terraform.tfvars.example terraform/terraform.tfvars
~~~

Completar `terraform.tfvars` con los CIDR aprobados, proyecto, service attachment GCP de Atlas y correo de alertas. El archivo está ignorado por Git. No incluir secretos ni URI MongoDB.

Terraform habilita las APIs requeridas para Compute Engine, GKE, Artifact Registry, IAM/WIF, Secret Manager, Cloud Logging y Cloud Monitoring. Cloud Billing API se habilita solo cuando se activa el presupuesto opcional.

## Validación y despliegue

~~~bash
terraform -chdir=terraform init
terraform -chdir=terraform fmt -check -recursive
terraform -chdir=terraform validate
terraform -chdir=terraform plan -var-file=terraform.tfvars -out=infra.tfplan
terraform -chdir=terraform show infra.tfplan
~~~

Revisar proyecto, región, recursos y acciones. No modificar la VPC preexistente vpc001.

~~~bash
terraform -chdir=terraform apply infra.tfplan
~~~

Terraform habilita las APIs necesarias y crea la infraestructura GCP. La configuración de Atlas y la carga de la URI en Secret Manager son pasos separados.

## Identidad y secretos

GitHub Actions usa OIDC + Workload Identity Federation; no se crean claves JSON.

El ServiceAccount de Kubernetes quotes/quotes-api accede únicamente a secret002. GKE Secret Manager CSI monta la versión latest como archivo en /var/run/secrets/mongodb/MONGO_URI. La aplicación lee la ruta mediante MONGO_URI_FILE.

Carga una nueva versión desde un archivo local protegido:

~~~bash
umask 077
gcloud secrets versions add secret002 --project=manlab01 --data-file=/ruta/segura/mongo-uri.txt
rm -f /ruta/segura/mongo-uri.txt
~~~

No mostrar el contenido del archivo ni guardarlo en el repositorio.

## CI/CD

Workflow: .github/workflows/deploy.yml  
Rama: feature/kambista-platform  
Variables del repositorio:
- DEPLOY_ENABLED=true
- PUBLIC_URL=https://136.69.79.233.sslip.io

El workflow valida, construye, publica la imagen sha-<commit>, aplica Kustomize, espera los rollouts y ejecuta smoke tests HTTPS.

## Estado y costos

El estado Terraform de este reto es local; no hay backend GCS configurado. Los archivos tfstate, tfplan y terraform.tfvars están excluidos de Git. En producción se recomienda un bucket GCS dedicado con versionado y acceso restringido.

GKE Autopilot, Load Balancer, IP global, NAT, PSC, Cloud Armor, Artifact Registry, Monitoring y Atlas pueden generar cargos. El presupuesto de Billing permanece sin configurar hasta confirmar moneda y permisos.

## Destrucción

No destruir antes de completar la revisión, la ventana de 48 horas desde la apertura del PR y recibir autorización.

~~~bash
terraform -chdir=terraform plan -destroy -var-file=terraform.tfvars -var="cluster_deletion_protection=false" -out=destroy.tfplan
terraform -chdir=terraform show destroy.tfplan
~~~

Aplicar únicamente después de revisar el plan:

~~~bash
terraform -chdir=terraform apply destroy.tfplan
~~~

Atlas no forma parte del estado Terraform; revisar por separado su endpoint PSC y el clúster.
