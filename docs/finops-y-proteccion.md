# FinOps y protección de recursos

## Límites no negociables

1. No modificar, eliminar, importar ni reutilizar recursos preexistentes en `manlab01`, especialmente la VPC `vpc001`, sus subredes, rutas, Cloud Router/NAT, peering y direcciones IP en uso.
2. No desplegar recursos facturables sin aprobación expresa.
3. No ejecutar `terraform apply` sin revisar el plan y su impacto.
4. No crear o cambiar recursos de MongoDB Atlas antes de confirmar costo total y compatibilidad de PSC.
5. No asumir que créditos promocionales equivalen a presupuesto recurrente.
6. Un presupuesto de facturación genera alertas; no constituye un límite duro ni apaga automáticamente recursos.

## Presupuesto

- Objetivo indicado por el usuario: S/ 15 diarios.
- Referencia mensual para 30 días: S/ 450.
- La moneda de la cuenta de facturación todavía no se ha podido verificar porque el usuario no tiene permisos sobre la cuenta de facturación.
- No convertir ni cargar S/ 450 como USD. Confirmar primero la moneda en Billing.
- Destinatario solicitado para alertas: definido localmente en `notification_email`; no publicar la dirección en el repositorio.
- Presupuesto de proyecto `budget002` preparado como recurso Terraform opcional (`enable_project_budget=false` por defecto), con alertas al 50%, 80%, 90% y 100% enviadas por `email-alerts002`. Para habilitarlo, confirmar la moneda y configurar `billing_account_id`, `billing_currency_code` y `monthly_budget_amount_units` en el archivo local ignorado. Google permite presupuestos limitados a un solo proyecto con permisos de propietario/editor del proyecto; los presupuestos de toda la cuenta requieren Billing Account Costs Manager o Billing Account Administrator. La consulta directa de la cuenta de facturación devolvió `PERMISSION_DENIED`.
- La arquitectura incluye GKE Autopilot regional, Load Balancer/Gateway, Cloud Armor, Artifact Registry, PSC y MongoDB Atlas. Cotizar el costo completo antes de habilitar operación continua.
- Evaluar costos de logging, direcciones IP, balanceador, Cloud NAT, PSC, Cloud Armor, almacenamiento de imágenes y egreso.

## Cloud Armor

- La política global de backend `armor002` se administra desde Terraform en `terraform/modules/public-edge`.
- Se adjunta al Service `nginx` del Gateway GKE mediante el manifiesto `k8s/base/backend-security-policy.yaml` y el recurso `GCPBackendPolicy/backend-security-002`.
- Incluye reglas WAF OWASP CRS 4.22 para SQL injection y XSS con sensibilidad 1; las coincidencias se rechazan con HTTP 403.
- No se habilitan Adaptive Protection, bot management ni funciones avanzadas adicionales.
- Cloud Monitoring tiene definido en Terraform el canal `email-alerts002`, asociado a la alerta de reinicios. El destinatario se configura en `terraform.tfvars` local. Este canal es independiente de las alertas del presupuesto de facturación.
- Cloud Armor genera cargos según el modelo de precios aplicable, políticas/reglas y volumen de solicitudes. Revisar los precios vigentes y el gasto real antes de producción.
- Revisar logs y falsos positivos después de habilitar tráfico real. No asumir que la política está protegiendo el backend hasta verificar `GCPBackendPolicy` con condición `Attached=True`.

## Convención de nombres y etiquetas

Los recursos GCP nuevos utilizan nombres secuenciales neutrales: `vpc002`, `subnet002`, `router002`, `nat002`, `gke002`, `registry002`, `psc002-ip`, `wif-pool002`, `sa-deployer002`, `secret002`, `ip002`, `cert002` y `armor002`.

Usar labels consistentes y neutrales, por ejemplo:
- `application=quotes-api`
- `environment=dev`
- `owner=platform`
- `managed_by=terraform`

## Billing Budgets

<img width="2920" height="1160" alt="image" src="https://github.com/user-attachments/assets/1a08b94a-4762-463b-9ca3-08e1d64b2450" />


## Aprobaciones

Antes de cualquier aprovisionamiento, presentar:
- Terraform plan completo.
- Lista de recursos nuevos y regiones.
- Estimación de costo, incluyendo Cloud Armor y balanceador.
- Riesgos y posibles dependencias.
- Confirmación de que no hay cambios o destrucciones de recursos existentes.
