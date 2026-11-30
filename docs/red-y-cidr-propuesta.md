# Diseño preliminar de red — Cloud Platform

**Proyecto:** `manlab01`  
**Región:** `us-central1`  
**VPC nueva:** `vpc002`  
**Subnet nueva:** `subnet002`  
**Estado:** propuesta revisada contra el inventario conocido; pendiente confirmar rutas corporativas y conectividad futura.

manlab01 ya contiene la VPC `vpc001` en `us-east1`. El inventario muestra las subredes `10.37.0.0/24`, `10.37.2.0/24` y `10.37.3.0/24`, además de `10.37.1.0/24` reservado con propósito `VPC_PEERING`. También existe el Cloud Router `craws01` y dos direcciones IP externas en uso. La nueva VPC `vpc002` será independiente en `us-central1`; no reutilizará ni modificará esos recursos.

## Objetivo

Crear una VPC custom-mode independiente con subnet regional, rangos secundarios de GKE, Cloud Router y Cloud NAT. No conectar ni reutilizar redes preexistentes. Los rangos propuestos no se solapan con los rangos inventariados de `vpc001`, pero se deben revisar rutas corporativas, VPN, Interconnect y futuras conexiones antes del apply.

## Propuesta de direccionamiento

| Elemento | CIDR propuesto | Estado |
|---|---|---|
| Subnet primaria | `10.40.0.0/20` | Revisado contra rangos conocidos; confirmar redes remotas |
| GKE Pods secondary range | `10.48.0.0/18` | Revisado contra rangos conocidos; confirmar redes remotas |
| GKE Services secondary range | `10.44.0.0/20` | Revisado contra rangos conocidos; confirmar redes remotas |
| GKE control plane | `172.16.0.0/28` | Revisado contra rangos conocidos; confirmar redes remotas |
| PSC endpoint | IP interna reservada dentro de subnet002 | Pendiente de Atlas |

Los cuatro rangos no se solapan entre sí ni con los rangos conocidos de `vpc001`. Se confirmó un peering de Private Services Access, sin rutas personalizadas importadas, y no se observaron VPN ni Interconnect. La ausencia de rutas corporativas externas debe confirmarse con el administrador de red antes del despliegue. PSC de Atlas es una conexión independiente; no se debe confundir con el peering de Private Services Access existente.

## Componentes de red previstos

- VPC custom-mode `vpc002`.
- Subnet regional `subnet002` en `us-central1`.
- Rangos secundarios `pods002` y `services002`.
- Private Google Access.
- VPC Flow Logs con agregación de un minuto, muestreo del 50% y metadatos excluidos.
- Cloud Router `router002` y Cloud NAT `nat002`.
- Endpoint PSC consumidor `psc002-ip` y forwarding rule `psc002-endpoint`, condicionado a la disponibilidad del service attachment de Atlas.
- Usar la cadena SRV privada PSC-aware que genera Atlas; no crear una zona Cloud DNS manual salvo que las instrucciones específicas del endpoint lo requieran.

## Topología de tráfico

`Cliente → External Application Load Balancer administrado por GKE Gateway → Nginx Service → Nginx Pods → quotes-api Service → API Pods → PSC endpoint → Atlas Service Attachment → MongoDB Atlas`

Gateway API configura el balanceador y las rutas; no representa un salto adicional después del balanceador.

## Próximas validaciones

1. Confirmar los rangos CIDR corporativos y cualquier conectividad híbrida.
2. Confirmar el modelo exacto de endpoint PSC de Atlas en GCP.
3. Confirmar región, plan de Atlas y requisitos DNS.
4. Validar cuotas regionales de IPs, subredes, GKE y balanceador.
5. Aprobar direccionamiento antes de aplicar Terraform.

No ejecutar `terraform apply` hasta cerrar estas validaciones.
