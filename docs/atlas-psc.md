# MongoDB Atlas — Private Service Connect

## Estado verificado

- Proyecto Atlas: challenge.
- Clúster: Cluster01, Dedicated M10, GCP CENTRAL_US.
- Región GCP equivalente: us-central1.
- Service attachment GCP: configurado en Atlas.
- Endpoint consumidor GCP: psc002-endpoint.
- IP privada del endpoint: 10.40.0.2.
- Estado de la conexión PSC en GCP: ACCEPTED.
- Estado del endpoint group/interfaz en Atlas: AVAILABLE.
- La API responde /health con HTTP 200 y mongo=connected.

## Arquitectura

GKE Autopilot gke002 en la VPC vpc002 se conecta a Cluster01 mediante GCP Private Service Connect. El tráfico privado usa el endpoint 10.40.0.2; Cloud NAT no es el camino de conexión a Atlas.

El URI privado se almacena en Secret Manager secret002 y se monta en el Pod mediante GKE Secret Manager CSI. La aplicación lee el archivo con MONGO_URI_FILE. No se guarda el URI en Git ni en manifiestos.

## Identificadores

~~~text
Service attachment:
projects/p-mqfn0qumkvd4sdrlmpoxea2i/regions/us-central1/serviceAttachments/sa-us-central1-6b0c715847499b6d2a7394f4

Atlas endpoint service ID:
6b0d1e01bddb1091308a82e5

GCP forwarding rule:
psc002-endpoint

IP privada:
10.40.0.2
~~~

## Verificación

~~~bash
gcloud compute forwarding-rules describe psc002-endpoint --region=us-central1 --project=manlab01 --format="yaml(name,IPAddress,pscConnectionStatus,pscConnectionId)"

atlas privateEndpoints gcp list --projectId 6b0c715847499b6d2a7394f4 --output json

kubectl get pods -n quotes
curl -i https://136.69.79.233.sslip.io/health
~~~

Resultados registrados:
- GCP PSC: ACCEPTED.
- Atlas endpoint: AVAILABLE.
- API: HTTP 200 y MongoDB connected.

<img width="2430" height="1334" alt="image" src="https://github.com/user-attachments/assets/b20f90e9-337d-4521-9c73-3ef854976c2f" />


## Consideraciones

- Atlas no es creado ni destruido por Terraform en este repositorio.
- No modificar el clúster Atlas existente, su tier ni su región como parte de una corrección de GCP.
- Revisar en Atlas la política de backup y retención contratada.
- Al finalizar la evaluación, retirar el endpoint privado y pausar/eliminar el clúster solo con autorización y después de confirmar la retención de datos.
