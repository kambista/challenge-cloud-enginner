# Arquitectura desplegada

**Estado:** servicio operativo en GCP. Validación realizada el 30/11/2026.

- URL: https://136.69.79.233.sslip.io
- Proyecto: manlab01
- Región: us-central1
- VPC/subred: vpc002 / subnet002
- Clúster: GKE Autopilot regional gke002
- Namespace: quotes

<img width="2430" height="1440" alt="image" src="https://github.com/user-attachments/assets/87ddd05b-4672-485e-9a6e-f03aad461879" />


## Flujo de solicitudes

1. El cliente accede a la IP pública mediante HTTPS. El certificado administrado por Google está ACTIVE y el Gateway reporta PROGRAMMED=True.
2. El balanceador externo redirige HTTP a HTTPS y envía el tráfico al backend NGINX.
3. Cloud Armor está asociado al backend service de NGINX mediante GCPBackendPolicy. La política WAF se evalúa en la infraestructura de Google antes de reenviar la solicitud al backend.
4. NGINX reenvía las solicitudes al Service interno quotes-api.
5. La API lee el URI privado desde Secret Manager mediante el CSI de GKE y se conecta a Atlas por PSC.
6. GitHub Actions construye la imagen, la publica en Artifact Registry y despliega los manifiestos en GKE usando Workload Identity Federation.
7. Cloud Monitoring recibe métricas de CPU, memoria y reinicios de contenedores.

## Estado comprobado

| Componente | Estado |
|---|---|
| Gateway quotes-gateway | PROGRAMMED=True |
| Certificado cert002 | ACTIVE |
| URL HTTPS | Responde |
| quotes-api | 2/2 réplicas Running en la última validación |
| NGINX | 2/2 réplicas Running en la última validación |
| MongoDB en /health | connected |
| PSC GCP | ACCEPTED |
| Endpoint Atlas | AVAILABLE |
| Cloud Armor GCPBackendPolicy | Attached=True |
| GitHub Actions | Ejecución 147: Success |

## Seguridad y límites

- Los nodos de GKE usan IP privada. El endpoint del plano de control está habilitado públicamente y se controla con IAM.
- El URI de MongoDB no se guarda en Git ni en manifiestos Kubernetes.
- Cloud Armor está configurado para rechazar con HTTP 403 las coincidencias de las reglas WAF SQLi/XSS, sensibilidad 1. La respuesta real y los falsos positivos deben comprobarse con pruebas y evidencia antes de afirmar efectividad frente a ataques.
- No se configuraron rate limiting, protección avanzada de bots ni Adaptive Protection.
- MongoDB Atlas es externo a Terraform; su ciclo de vida y backups se gestionan por separado.
