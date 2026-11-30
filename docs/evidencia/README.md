# Evidencias de entrega

Las evidencias deben corresponder al entorno real. No se marcan como completas hasta adjuntarlas al repositorio.

## Estado actual

| Requisito | Estado |
|---|---|
| URL pública HTTPS | Verificada: https://136.69.79.233.sslip.io |
| `GET /health` | HTTP 200; MongoDB conectado en la última validación |
| `GET /quotes` | HTTP 200; lista vacía en la última validación |
| `POST /quotes` | Implementado; falta prueba funcional con dato sintético |
| Pods y Services GKE | Captura existente|
| Gateway y certificado | Captura existente |
| GitHub Actions | Captura existente |
| Artifact Registry | Captura existente |
| Cloud Monitoring | Dashboard y alerta configurados |
| Cloud Armor | Política asociada |
| Ventana de 48 horas | Iniciada |

## Recolectar salidas

Desde la raíz del repositorio, con `gcloud` y `kubectl` autenticados:

```bash
chmod +x scripts/collect-evidence.sh
./scripts/collect-evidence.sh
```

El script guarda salidas de Kubernetes, Gateway, HPA, Artifact Registry, Monitoring, Cloud Armor, PSC y las pruebas HTTPS en esta carpeta. Revisa cada archivo antes de subirlo. No publiques credenciales, URI de MongoDB, tokens ni kubeconfig.

Para validar también la escritura en MongoDB, y solo si confirmas que Cluster01 es el entorno de prueba, ejecuta:

```bash
RUN_POST_TEST=true ./scripts/collect-evidence.sh
```

Esto crea una cotización sintética con `source=prueba-tecnica` y la consulta de nuevo. El registro queda almacenado en Atlas; conserva la evidencia y elimínalo después desde Atlas. No lo ejecutes contra una base con datos reales.

## Capturas que exige la entrega
- URL pública (o IP) del servicio desplegado funcionando. Mantén el servicio vivo durante al menos 48 horas después de abrir el PR para que podamos probarlo.
 https://136.69.79.233.sslip.io/
 <img width="1192" height="662" alt="image" src="https://github.com/user-attachments/assets/0050065f-5249-4bfd-97f4-114e11c5c368" />
-Captura de Artifact Registry con al menos una imagen de la app.
<img width="2930" height="1114" alt="image" src="https://github.com/user-attachments/assets/374f641f-b579-4a5b-9819-af415bb639ef" />
-Salida de curl https://tu-url/health y curl https://tu-url/quotes.
<img width="1592" height="824" alt="image" src="https://github.com/user-attachments/assets/c5b2c239-0ee2-4b40-8c3f-e5825c8ce394" />
- [ ] `01-kubernetes.png`: salida de `kubectl get pods,svc,ingress -A`, mostrando los Pods del reto en estado Running.
<img width="1894" height="1840" alt="image" src="https://github.com/user-attachments/assets/3bd1ee61-119e-4e56-8a0c-014a89c7643e" />
<img width="1726" height="398" alt="image" src="https://github.com/user-attachments/assets/70df8109-8a62-40aa-bf2f-7b10c21f9591" />

- [ ] `02-gateway-https.png`: Gateway PROGRAMMED y certificado ACTIVE.
      <img width="1206" height="406" alt="image" src="https://github.com/user-attachments/assets/cb146a04-989a-455d-8d6a-412886491d3b" />

- [ ] `03-github-actions.png`: ejecución #147 en verde.
      <img width="2048" height="1169" alt="image" src="https://github.com/user-attachments/assets/bcc9c4a1-6ecf-4485-a6aa-ed02d82302ca" />

- [ ] `04-artifact-registry.png`: imagen de quotes-api con el tag SHA desplegado.
      <img width="1424" height="408" alt="image" src="https://github.com/user-attachments/assets/5f57b29b-6391-4649-8aca-356d30a87d20" />

- [ ] `05-cloud-monitoring.png`: dashboard con CPU, memoria y reinicios.
<img width="2440" height="1576" alt="image" src="https://github.com/user-attachments/assets/b3ef2663-bcf7-4772-9154-dc783bf3d44a" />

- [ ] `06-alert-policy.png`: política de alerta habilitada y condición.
<img width="2370" height="1544" alt="image" src="https://github.com/user-attachments/assets/c10b702d-d645-4b2d-88d7-5e5f49887542" />

- [ ] `07-cloud-armor.png`: política armor002 asociada al backend NGINX.
      <img width="2432" height="1636" alt="image" src="https://github.com/user-attachments/assets/71e45c71-8629-42b3-87ae-108245877d20" />


Pruebas manuales en este entorno:

```bash
curl -i 'https://136.69.79.233.sslip.io/quotes?q=%27%20OR%201%3D1--'
curl -i 'https://136.69.79.233.sslip.io/quotes?q=%3Cscript%3Ealert(1)%3C%2Fscript%3E'
```

Guardar las respuestas. El resultado esperado de una coincidencia WAF es HTTP 403; si no ocurre, registrar el resultado real y no afirmar que la regla bloqueó la solicitud.
- [ ] `09-psc-atlas.png`: PSC ACCEPTED en GCP y endpoint AVAILABLE en Atlas.

## Salidas HTTP

El script genera:
- `10-health.txt`: respuesta de `GET /health`.
- `11-quotes.txt`: respuesta de `GET /quotes`.

La última validación de `GET /quotes` devolvió `count=0` e `items=[]`. El endpoint `POST /quotes` está implementado, pero falta probarlo con un registro sintético. El modo opcional genera `12-post-quotes.txt`, `13-get-test-quote.txt` y `12-post-test-pair.txt`.

## Registro de disponibilidad de 48 horas

El periodo empieza al abrir el PR hacia `kambista/challenge-cloud-enginner`. Mantener el servicio disponible durante al menos 48 horas desde esa apertura.

- **PR:**
- **Fecha/hora de apertura (UTC):**
- **Fecha/hora de fin (UTC):**
- **Verificación inicial:**
- **Verificación intermedia:**
- **Verificación final:**
- **Incidentes:**

No destruir recursos durante la ventana. Después de la revisión y confirmación de recepción, ejecutar la limpieza autorizada de Terraform y revisar Atlas por separado.

## Ejecución del pipeline

[GitHub Actions — ejecución #147](https://github.com/jorge2026/challenge-cloud-enginner/actions/runs/46399615276)
