# Decisiones técnicas

## 1. GKE Autopilot

Se eligió GKE Autopilot regional en us-central1. La API es stateless y requiere al menos dos réplicas. Autopilot reduce la administración de node pools y capacidad.

**Trade-off:** menos control del plano de cómputo y costo continuo del clúster regional. Los nodos usan IP privada; el endpoint del plano de control permanece público y debe protegerse con IAM.

## 2. MongoDB Atlas y Private Service Connect

MongoDB se mantiene fuera de Kubernetes para no operar StatefulSet, PVC, upgrades y backups dentro del clúster.

- Clúster: Cluster01, Dedicated M10, GCP CENTRAL_US.
- Service attachment: configurado en Atlas.
- Endpoint consumidor GCP: psc002-endpoint, IP 10.40.0.2.
- Estado GCP PSC: ACCEPTED.
- Estado del endpoint Atlas: AVAILABLE.
- La API confirma la conexión con MongoDB mediante /health.

**Trade-off:** Atlas tiene costo independiente y su configuración, backups y restauración se administran fuera de Terraform.

## 3. Exposición y proxy

Se usa GKE Gateway API con la clase gke-l7-global-external-managed. Google Cloud crea el Application Load Balancer externo; el certificado administrado cert002 está ACTIVE y el Gateway está PROGRAMMED.

NGINX se mantiene como reverse proxy interno delante de quotes-api. HTTP redirige a HTTPS.

## 4. CI/CD e identidad

GitHub Actions construye y publica la imagen en Artifact Registry y despliega Kustomize en GKE. La autenticación usa OIDC y Workload Identity Federation, sin claves JSON.

La ejecución #147 terminó en Success. El pipeline publica cada imagen con el tag inmutable sha-<commit>.

## 5. Secretos

El URI de Atlas se almacena en Secret Manager, secret002, y se monta mediante el add-on CSI de GKE. La API lee el archivo mediante MONGO_URI_FILE. No se versionan credenciales.

## 6. Escalado y disponibilidad

- quotes-api: mínimo 2 réplicas, rolling update con maxUnavailable=0.
- NGINX: 2 réplicas.
- HPA de quotes-api: mínimo 2, máximo 5; objetivo CPU 70%.
- Readiness, liveness y startup probes configuradas.

La prueba de carga y la evidencia de escalado del HPA quedan como bonus pendiente.

## 7. Observabilidad

Cloud Monitoring contiene un dashboard con CPU, memoria y reinicios de contenedores. La alerta detecta más de dos reinicios en cinco minutos y usa el canal email-alerts002.

La configuración está creada. La evidencia visual debe adjuntarse al repositorio; la recepción efectiva del correo debe comprobarse por separado.

## 8. Seguridad perimetral — bonus

Cloud Armor armor002 se administra con Terraform y está asociada al backend NGINX mediante GCPBackendPolicy/backend-security-002. GKE reporta Attached=True.

La política usa OWASP CRS 4.22 para SQLi y XSS, sensibilidad 1 y acción deny(403). No se han configurado rate limiting, bot management ni Adaptive Protection. Las pruebas de bloqueo y falsos positivos quedan pendientes de evidencia.

## 9. Estado y costos

El estado de Terraform es local para el reto y está excluido de Git. En producción se usaría un backend GCS dedicado con versionado y acceso restringido.

GKE Autopilot, Load Balancer, IP global, Cloud NAT, PSC, Cloud Armor, Artifact Registry, Monitoring y Atlas pueden generar cargos. Se habilitó el presupuesto de Billing.

## 12. Fase 2

- Probar POST /quotes con datos sintéticos.
- Ejecutar pruebas WAF y revisar logs.
- Ejecutar una prueba de carga y documentar el HPA.
- Verificar política de backup y realizar una prueba de restauración de Atlas.
- Evaluar rate limiting y autenticación para operaciones de escritura.
- Evaluar Helm/GitOps, canary y despliegue multi-región.
