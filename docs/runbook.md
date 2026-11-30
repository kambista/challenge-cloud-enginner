# Runbook — quotes-api

## 1. Resumen del servicio

- **Servicio:** quotes-api.
- **Responsable:** propietario del fork.
- **Repositorio:** https://github.com/jorge2026/challenge-cloud-enginner
- **Rama de entrega:** `feature/kambista-platform`.
- **URL pública:** https://136.69.79.233.sslip.io
- **Entorno:** reto técnico (no es un entorno productivo de Kambista).
- **Proyecto GCP:** `manlab01`.
- **Región:** `us-central1`.
- **Clúster:** GKE Autopilot regional `gke002`.
- **Namespace:** `quotes`.
- **On-call:** responsable del reto.

## 2. Diagrama de arquitectura

Diagrama final: [docs/arquitectura.md](./arquitectura.md).

La solución usa Gateway API y balanceador HTTPS de Google, Cloud Armor, NGINX, quotes-api en GKE y MongoDB Atlas mediante Private Service Connect.

## 3. Objetivos de servicio

Son objetivos de referencia, no SLO medidos ni compromisos de producción.

| Métrica | Objetivo de referencia | Estado de medición |
|---|---:|---|
| Disponibilidad | 99 % mensual | No se ha medido durante un mes |
| Latencia p95 | Menor a 500 ms | No hay métrica p95 configurada |
| Errores HTTP 5xx | Menor a 1 % | Alerta configurada en Cloud Monitoring |
| Reinicios de contenedor | Máximo 2 en 5 minutos | Alerta configurada en Cloud Monitoring |

El dashboard monitorea CPU, memoria y reinicios de contenedores. Logs de aplicación y contenedores se envían a Cloud Logging mediante la integración de GKE.

## 4. Accesos y herramientas

### Consola GCP

[Proyecto manlab01](https://console.cloud.google.com/home/dashboard?project=manlab01)

### Conectar al clúster

```bash
gcloud config set project manlab01
gcloud container clusters get-credentials gke002 \
  --region us-central1 --project manlab01

gcloud config get-value project
kubectl config current-context
```

### Consultas operativas

```bash
kubectl get pods,svc,ingress -A
kubectl get gateway,httproute -n quotes
kubectl get hpa -n quotes
kubectl logs -n quotes deployment/quotes-api --tail=200
kubectl get events -n quotes --sort-by=.lastTimestamp
```

- **Dashboard:** [Cloud Monitoring](https://console.cloud.google.com/monitoring/dashboards?project=manlab01).
- **Alertas:** [Políticas de alerta](https://console.cloud.google.com/monitoring/alerting/policies?project=manlab01).
- **Pipeline:** [GitHub Actions](https://github.com/jorge2026/challenge-cloud-enginner/actions).
- **Imagen:** `us-central1-docker.pkg.dev/manlab01/registry002/quotes-api:sha-<commit>`.
- **Logs:** [Cloud Logging](https://console.cloud.google.com/logs/query?project=manlab01).

No compartir kubeconfig, credenciales ni el contenido del secreto de MongoDB.

## 5. Despliegue

### Despliegue habitual

El despliegue se ejecuta desde GitHub Actions al hacer push a `feature/kambista-platform` o mediante `workflow_dispatch`.

El pipeline:
1. Valida formato y configuración de Terraform.
2. Valida sintaxis de Node.js y construye la imagen Docker.
3. Se autentica en GCP mediante Workload Identity Federation.
4. Publica la imagen en Artifact Registry con tags `sha-<commit>` y `latest`.
5. Aplica los manifiestos de `k8s/base`.
6. Espera los rollouts de `quotes-api` y `nginx`.
7. Ejecuta pruebas HTTPS de `/health` y `/quotes`.

Variables de repositorio requeridas:
- `DEPLOY_ENABLED=true`.
- `PUBLIC_URL=https://136.69.79.233.sslip.io`.

No se usan claves JSON de Service Accounts.

### Despliegue manual de emergencia

No es el procedimiento habitual. Si se requiere una intervención manual, registrar el motivo, el commit y los comandos ejecutados. Después, sincronizar el repositorio y el clúster mediante el pipeline para evitar diferencias entre lo desplegado y lo versionado.

## 6. Rollback

Revisar las revisiones disponibles:

```bash
kubectl rollout history deployment/quotes-api -n quotes
kubectl rollout history deployment/nginx -n quotes
```

Revertir la API y comprobar el resultado:

```bash
kubectl rollout undo deployment/quotes-api -n quotes
kubectl rollout status deployment/quotes-api -n quotes --timeout=300s
```

Si el cambio afectó el esquema de MongoDB, comprobar compatibilidad antes del rollback. Después, corregir el repositorio y ejecutar el pipeline para mantener la misma versión en Git y GKE.

## 7. Diagnóstico

### API no está Ready

```bash
kubectl get pods -n quotes -o wide
kubectl describe pods -n quotes -l app.kubernetes.io/name=quotes-api
kubectl logs -n quotes deployment/quotes-api --tail=200
kubectl logs -n quotes deployment/quotes-api --previous --tail=200
kubectl get events -n quotes --sort-by=.lastTimestamp
```

Revisar el montaje CSI, `SecretProviderClass`, permisos de Workload Identity, resolución DNS, PSC y conectividad con Atlas. No imprimir `MONGO_URI`.

### NGINX devuelve 502 o 503

```bash
kubectl get endpoints -n quotes nginx quotes-api
kubectl logs -n quotes deployment/nginx --tail=200
kubectl describe service quotes-api -n quotes
```

Confirmar que la API tenga endpoints Ready y que NGINX reenvíe a `quotes-api:3000`.

### Gateway o HTTPS falla

```bash
kubectl describe gateway quotes-gateway -n quotes
kubectl describe httproute quotes-route -n quotes
gcloud compute ssl-certificates describe cert002 --global --project=manlab01
```

Verificar `PROGRAMMED=True`, certificado `ACTIVE`, IP global y hostname.

### MongoDB no conecta

Comprobar `/health`, estado del endpoint PSC en GCP y disponibilidad del endpoint en Atlas. Revisar que el secreto esté montado y que la cuenta de servicio de Kubernetes tenga acceso a `secret002`. No mostrar URI ni contraseña.

## 8. Escalado

- **Horizontal:** HPA de `quotes-api`, mínimo 2 y máximo 5 réplicas, objetivo de CPU 70 %.
- **Vertical:** modificar `resources.requests` y `resources.limits` en `k8s/base/quotes-api-deployment.yaml`, revisar el cambio y desplegar por pipeline.
- **Clúster:** GKE Autopilot administra la capacidad de nodos.

No usar `kubectl scale` como ajuste permanente porque el HPA administra las réplicas. La evidencia de una prueba de carga y del escalado automático queda pendiente.

## 9. Backups y recuperación

- **Base de datos:** MongoDB Atlas Cluster01, fuera de GKE.
- **Estado de backups:** la política contratada, frecuencia y retención deben confirmarse en Atlas. No se ha adjuntado evidencia de backup ni se ha probado una restauración.
- **Responsable:** administrador del proyecto Atlas.

Antes de producción:
1. Confirmar que el plan de Atlas incluya backups administrados.
2. Definir frecuencia, retención y punto objetivo de recuperación.
3. Ejecutar una restauración en un entorno aislado.
4. Documentar resultado, duración y validación de datos.

No se debe eliminar el clúster ni el endpoint Atlas sin autorización y sin confirmar la retención de datos.

## 10. Rotación de secretos

El URI se almacena en Secret Manager (`secret002`) y se monta en `/var/run/secrets/mongodb/MONGO_URI` mediante GKE Secret Manager CSI.

1. Crear o rotar el usuario de aplicación en Atlas.
2. Guardar la nueva URI en un archivo local con permisos restringidos.
3. Publicar una nueva versión del secreto:

```bash
umask 077
gcloud secrets versions add secret002 \
  --project=manlab01 \
  --data-file=/ruta/segura/mongo-uri.txt
rm -f /ruta/segura/mongo-uri.txt
```

4. Esperar la actualización del montaje CSI o reiniciar el Deployment si corresponde.
5. Validar `/health` con `mongo=connected`.
6. Revocar la credencial anterior después de confirmar la nueva conexión.

Nunca guardar URI o contraseña en Git, YAML, logs o argumentos de comandos.

## 11. Costos

Los recursos facturables incluyen GKE Autopilot, balanceador e IP global, Cloud NAT, PSC, Cloud Armor, Artifact Registry, Monitoring y MongoDB Atlas.

- **Meta de control indicada para el reto:** S/ 15 por día (referencia de S/ 450 por 30 días).
- **Presupuesto de Cloud Billing:** no habilitado. La moneda y los permisos de la cuenta de facturación no se pudieron confirmar.
- **Estimación total:** pendiente de cotización con la región, uso real y plan de Atlas. No se publica un importe no verificado.
- **Control:** revisar Billing y alertas de presupuesto; un presupuesto de Google Cloud notifica, pero no detiene automáticamente los recursos.


## 12. Escalamiento del incidente

1. Confirmar impacto con `/health`, `/quotes`, Gateway y estado de los Pods.
2. Revisar eventos, logs, métricas y conectividad a Atlas.
3. Si no se recupera el servicio, aplicar rollback de la API y registrar la acción.
4. Si persiste, escalar al responsable del proyecto GCP o Atlas según el componente afectado.
5. Registrar inicio, impacto, acciones y recuperación.



## 13. Registro de incidente / postmortem

No se han reportado incidentes de producción de este servicio. Usar esta plantilla si ocurre uno:

- **Fecha y hora:**
- **Qué ocurrió:**
- **Impacto:**
- **Duración:**
- **Línea de tiempo:**
- **Causa raíz:**
- **Qué funcionó:**
- **Qué se debe mejorar:**
- **Acciones correctivas:**
- **Responsable y fecha objetivo:**

## 14. Contactos y soporte externo

- **Responsable del despliegue:** propietario del fork.
- **GCP:** [Consola del proyecto](https://console.cloud.google.com/home/dashboard?project=manlab01) · [Soporte](https://cloud.google.com/support).
- **MongoDB Atlas:** [Consola del proyecto](https://cloud.mongodb.com/) · [Soporte](https://www.mongodb.com/support).
- **Contacto de Kambista:** canal habitual con la persona que envió el reto; el correo o usuario de Slack no figura en el repositorio.

---

**Última actualización:** 30/11/2026  
**Actualizado por:** responsable del fork.
