# Kubernetes — quotes-api

Manifiestos desplegados en GKE Autopilot `gke002`, namespace `quotes`. El despliegue se realiza mediante GitHub Actions; no aplicar cambios manuales sin registrarlos en el repositorio.

## Arquitectura

`Gateway API → balanceador HTTPS → Cloud Armor → Service nginx → Deployment nginx → Service quotes-api → Deployment quotes-api → MongoDB Atlas`.

MongoDB está fuera del clúster. La API obtiene la URI desde Secret Manager mediante GKE Secret Manager CSI y la monta como archivo de solo lectura en `/var/run/secrets/mongodb/MONGO_URI`. No se crea un Kubernetes Secret con la URI.

## Recursos incluidos

- Namespace `quotes` con Pod Security Admission en modo `restricted`.
- Deployment `quotes-api`: 2 réplicas, rolling update, recursos, contexto de seguridad, startup/readiness/liveness probes y distribución entre zonas.
- Service interno `quotes-api`.
- HPA de `quotes-api`: mínimo 2, máximo 5 réplicas y objetivo CPU 70 %.
- Deployment `nginx`: 2 réplicas, usuario sin privilegios, configuración versionada y endpoint de salud.
- Service interno `nginx`.
- Gateway API y HTTPRoute para la clase `gke-l7-global-external-managed`.
- GCPBackendPolicy `backend-security-002`, que asocia Cloud Armor `armor002` al Service `nginx`.
- SecretProviderClass `quotes-api-secrets` para leer el secreto desde Secret Manager.

## NGINX

La configuración está en [`k8s/base/nginx.conf`](base/nginx.conf). Kustomize genera el ConfigMap `nginx-config` a partir de ese archivo y actualiza automáticamente la referencia del Deployment.

NGINX:
- Reenvía las solicitudes a `quotes-api:3000`.
- Conserva `X-Forwarded-Proto` enviado por el balanceador HTTPS.
- Configura `Host`, `X-Forwarded-For` y `X-Real-IP`.
- Limita el cuerpo a 1 MiB y define timeouts de conexión y lectura.
- Expone `/healthz` para sus probes.

## Imagen

Artifact Registry:

```text
us-central1-docker.pkg.dev/manlab01/registry002/quotes-api:sha-<commit>
```

El workflow actualiza el tag en el entorno de ejecución antes de aplicar Kustomize. No se debe desplegar una etiqueta placeholder desde una sesión manual.

## Probes

- Startup y liveness de la API: TCP en el puerto 3000.
- Readiness de la API: `GET /ready`; responde 200 solo cuando MongoDB está conectado.
- NGINX: `GET /healthz`.

La liveness TCP evita reiniciar la API únicamente por una interrupción temporal de MongoDB. El endpoint público `/health` devuelve 503 cuando la base no está conectada.

## Secreto

Antes de que la API arranque debe existir una versión en Secret Manager:
- Proyecto: `manlab01`.
- Secreto: `secret002`.
- Archivo montado: `/var/run/secrets/mongodb/MONGO_URI`.

Terraform crea el secreto y asigna acceso a la identidad de la carga. La carga del valor se realiza por separado desde un archivo local protegido. No publicar el valor en Git, manifiestos, logs ni argumentos de comandos.

## Gateway y costos

El Gateway crea recursos de balanceo de Google Cloud y genera cargos. Usa la IP global `ip002`, el certificado administrado `cert002` y redirige HTTP a HTTPS.

Antes de publicar el servicio, comprobar:
- Gateway `quotes-gateway`: `PROGRAMMED=True`.
- Certificado `cert002`: `ACTIVE`.
- HTTPRoute asociadas y backend NGINX saludable.

Cloud Armor debe reportar `Attached=True` en `GCPBackendPolicy/backend-security-002`.

## Validación

Desde la raíz del repositorio:

```bash
kubectl kustomize k8s/base
kubectl apply --dry-run=client -k k8s/base
```

La validación local no confirma que el clúster tenga las APIs, GatewayClass ni permisos necesarios. El despliegue real se realiza mediante GitHub Actions.

Después del despliegue:

```bash
kubectl get pods,svc,ingress -A
kubectl get gateway,httproute -n quotes
kubectl get hpa -n quotes
kubectl get gcpbackendpolicy backend-security-002 -n quotes
```

