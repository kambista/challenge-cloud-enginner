# Reto Cloud Engineer — Kambista

## Estado de la implementación

**Desplegado y operativo en GCP.** Última validación: 30/11/2026.

- **URL:** https://136.69.79.233.sslip.io
- **Proyecto:** manlab01
- **Región:** us-central1
- **Clúster:** GKE Autopilot regional, gke002
- **Namespace:** quotes

| Componente | Estado |
|---|---|
| Terraform e infraestructura GCP | Desplegados |
| GKE y NGINX | 2 réplicas Running cada uno |
| quotes-api | 2 réplicas Running |
| MongoDB Atlas por PSC | Conectado |
| Gateway y certificado HTTPS | PROGRAMMED / ACTIVE |
| Artifact Registry | Imagen publicada |
| GitHub Actions | Ejecución 147: Success |
| Cloud Monitoring y alerta | Configurados |
| Cloud Armor | Asociado: Attached=True |
| PR y ventana de disponibilidad de 48 h | Enviado |

### Pruebas verificadas

- HTTPS /health: HTTP 200; MongoDB: connected.
- HTTPS /quotes: HTTP 200; actualmente devuelve count=0 e items=[].
- HTTP redirige a HTTPS con código 301.
- GitHub Actions publicó y desplegó la imagen identificada por el commit de la ejecución.
- Rollout de quotes-api completado con 2/2 Pods Running.

## Arquitectura

GCP con Terraform, GKE Autopilot, Gateway API, balanceador externo HTTPS, NGINX como reverse proxy, Node.js/Express, MongoDB Atlas mediante Private Service Connect, Secret Manager, Artifact Registry, GitHub Actions con Workload Identity Federation, Cloud Monitoring y Cloud Armor.

Diagrama: [docs/arquitectura.md](docs/arquitectura.md)  
Decisiones: [docs/decisiones.md](docs/decisiones.md)  
Runbook: [docs/runbook.md](docs/runbook.md)  
Evidencias: [docs/evidencia/README.md](docs/evidencia/README.md)  
Recolección de evidencias: [scripts/collect-evidence.sh](scripts/collect-evidence.sh)  
Terraform: [terraform/README.md](terraform/README.md)  
Conexión Atlas PSC: [docs/atlas-psc.md](docs/atlas-psc.md)  
Enunciado original: [CHALLENGE.md](CHALLENGE.md)  
Preguntas frecuentes: [docs/FAQ.md](docs/FAQ.md)

## Recursos principales

| Recurso | Nombre / valor |
|---|---|
| VPC / subnet | vpc002 / subnet002 |
| Cloud Router / NAT | router002 / nat002 |
| GKE | gke002 |
| Artifact Registry | us-central1-docker.pkg.dev/manlab01/registry002 |
| Secret Manager | secret002 |
| PSC consumidor | psc002-endpoint · 10.40.0.2 |
| Gateway IP | 136.69.79.233 |
| Hostname | 136.69.79.233.sslip.io |
| Certificado | cert002 |
| Cloud Armor | armor002 |

La VPC preexistente vpc001 no se modifica.

Configuración NGINX versionada: [k8s/base/nginx.conf](k8s/base/nginx.conf).

## Despliegue desde cero

### Requisitos

- gcloud, Terraform, Docker, kubectl y Git.
- Permisos para crear recursos en el proyecto GCP.
- Proyecto MongoDB Atlas con clúster compatible con GCP Private Service Connect.
- Fork del repositorio y permisos para configurar variables de GitHub Actions.

### 1. Configurar Terraform

Desde la raíz del repositorio:

~~~bash
gcloud config set project manlab01
cp terraform/terraform.tfvars.example terraform/terraform.tfvars
~~~

Completar terraform.tfvars con los CIDR aprobados, el identificador del proyecto, el service attachment GCP entregado por Atlas y el correo que recibirá alertas de Monitoring. No subir terraform.tfvars al repositorio.

~~~bash
terraform -chdir=terraform init
terraform -chdir=terraform fmt -check -recursive
terraform -chdir=terraform validate
terraform -chdir=terraform plan -var-file=terraform.tfvars -out=infra.tfplan
terraform -chdir=terraform show infra.tfplan
~~~

Revisar el plan. No debe modificar vpc001 ni recursos existentes ajenos a este reto. Aplicar únicamente después de aprobar el alcance y el costo:

~~~bash
terraform -chdir=terraform apply infra.tfplan
~~~

El estado de Terraform se mantiene local para este reto. No subir archivos tfstate ni planes. Para producción, usar un backend GCS dedicado, con versionado y acceso restringido.

### 2. Configurar Atlas y el secreto

Crear o registrar el endpoint privado GCP en Atlas, confirmar PSC ACCEPTED/AVAILABLE y obtener la cadena SRV privada.

Cargar la URI en Secret Manager desde un archivo local protegido:

~~~bash
umask 077
gcloud secrets versions add secret002 --project=manlab01 --data-file=/ruta/segura/mongo-uri.txt
rm -f /ruta/segura/mongo-uri.txt
~~~

No incluir la URI en Git, Terraform, YAML, logs ni argumentos de comandos. La API la lee mediante el montaje CSI en /var/run/secrets/mongodb/MONGO_URI.

### 3. Configurar GitHub Actions

En Settings → Secrets and variables → Actions → Variables, crear:

- DEPLOY_ENABLED = true
- PUBLIC_URL = https://136.69.79.233.sslip.io

El workflow usa Workload Identity Federation; no requiere claves JSON. Los pushes a feature/kambista-platform y la ejecución manual disparan el workflow.

### 4. Desplegar y validar

~~~bash
gcloud container clusters get-credentials gke002 --region=us-central1 --project=manlab01

kubectl get pods,svc,ingress -A
kubectl get gateway,httproute -n quotes
kubectl get hpa -n quotes
kubectl rollout status deployment/quotes-api -n quotes --timeout=300s
kubectl rollout status deployment/nginx -n quotes --timeout=300s

curl -i https://136.69.79.233.sslip.io/health
curl -i https://136.69.79.233.sslip.io/quotes
~~~


## Decisiones y alcance

- **GKE Autopilot regional:** reduce la administración de nodos; los nodos usan IP privada. El endpoint del plano de control permanece público y se controla mediante IAM.
- **MongoDB Atlas fuera de GKE:** evita operar una base de datos StatefulSet/PVC. La conexión de aplicación usa PSC.
- **Gateway API + NGINX:** el balanceador termina TLS y NGINX funciona como reverse proxy interno.
- **Secret Manager CSI:** el secreto se monta como archivo; no se guarda en Kubernetes Secret ni en Git.
- **WIF:** GitHub Actions se autentica sin claves JSON.
- **HPA:** mínimo 2, máximo 5 réplicas; objetivo CPU 70%.
- **Cloud Armor (bonus):** WAF OWASP CRS 4.22 para SQLi/XSS, sensibilidad 1; política asociada al backend NGINX.
- **Observabilidad:** dashboard con CPU, memoria y reinicios; alerta por más de dos reinicios en cinco minutos.

## Costos y limpieza

GKE Autopilot, Load Balancer, IP global, Cloud NAT, PSC, Cloud Armor, Artifact Registry, Monitoring y Atlas pueden generar cargos. El presupuesto de facturación no está habilitado en Terraform porque no se ha confirmado la moneda ni el acceso a la cuenta de Billing.

Después de la revisión, autorización y ventana de 48 horas:

~~~bash
terraform -chdir=terraform plan -destroy -var-file=terraform.tfvars -var="cluster_deletion_protection=false" -out=destroy.tfplan
terraform -chdir=terraform show destroy.tfplan
~~~

Aplicar solo después de revisar el plan y confirmar que afecta exclusivamente a los recursos de este entorno:

~~~bash
terraform -chdir=terraform apply destroy.tfplan
~~~

MongoDB Atlas y su configuración privada deben revisarse por separado porque no los crea ni administra Terraform.
