# Laboratorio V1: VPN IPsec IKEv2 entre routers Cisco

**Video de demostración:** https://youtu.be/ID_DEL_VIDEO

**Estudiante:** Lisbeth Gómez · **Matrícula:** 2025-0701

---

## Propósito del laboratorio

Una empresa que utiliza únicamente routers Cisco debe cifrar la comunicación entre sus dos sedes. El laboratorio implementa en GNS3 una VPN site-to-site con IKEv2 e IPsec sobre una interfaz virtual de túnel (VTI) entre R1 y R2, a través de un ISP que no conoce las redes privadas.

Se demuestra el direccionamiento basado en la matrícula, la salida a Internet simulada con NAT y DHCP, la VLAN de usuarios con Port Security, las asociaciones de seguridad IKEv2 e IPsec, la dependencia del túnel para llegar al servidor y la comparación entre tráfico cifrado (ESP) y tráfico sin cifrar hacia Internet.

## Topología

![Topología en GNS3](imagenes/01-topologia-gns3.png)

![Diagrama lógico](imagenes/diagramas/01-topologia-general.svg)

| Equipo | Función |
|---|---|
| R1-LGOMEZ-0701 | Sede de usuarios: gateway, DHCP, NAT/PAT, ruta por defecto y extremo VTI |
| SW1-LGOMEZ-0701 | VLAN 10, trunk hacia R1 y Port Security |
| R2-LGOMEZ-0701 | Sede del servidor: NAT/PAT, ruta por defecto y extremo VTI |
| ISP-LGOMEZ-0701 | Tránsito entre sedes y Loopback 8.8.8.8 que simula Internet |
| PC-usuarios | Cliente VPCS con dirección por DHCP |
| Servidor WEB | Ubuntu con SSH y Apache |

## Tabla de direccionamiento

| Dispositivo | Interfaz | Dirección | Prefijo |
|---|---|---|---|
| R1 | Fa0/0.10 (VLAN 10) | 10.7.1.1 | /26 |
| R1 | Fa0/1 | 200.7.1.2 | /30 |
| R1 | Tunnel0 | 10.7.1.97 | /30 |
| ISP | Fa0/0 | 200.7.1.1 | /30 |
| ISP | Fa0/1 | 200.7.1.5 | /30 |
| ISP | Loopback0 | 8.8.8.8 | /32 |
| R2 | Fa0/0 | 200.7.1.6 | /30 |
| R2 | Fa0/1 | 10.7.1.65 | /27 |
| R2 | Tunnel0 | 10.7.1.98 | /30 |
| Servidor WEB | eth0 | 10.7.1.66 | /27 |
| PC-usuarios | NIC | 10.7.1.11 (DHCP) | /26 |

Redes privadas: usuarios `10.7.1.0/26`, servidor `10.7.1.64/27` y túnel `10.7.1.96/30`.

---

## Objetivo 1: Direccionamiento y conectividad base

Los equipos de red llevan el nombre y la matrícula en el hostname y en el banner. La topología muestra el nombre y la matrícula.

![Interfaces R1](imagenes/02-r1-interfaces.png)

![Interfaces R2](imagenes/03-r2-interfaces.png)

![Interfaces ISP](imagenes/04-isp-interfaces.png)

Conectividad de R1 y R2 con el ISP:

![Ping R1 a ISP](imagenes/05-r1-ping-isp.png)

![Ping R2 a ISP](imagenes/06-r2-ping-isp.png)

## Objetivo 2: Base de Internet

### Rutas por defecto

R1 envía su tráfico por defecto hacia 200.7.1.1 y R2 hacia 200.7.1.5.

![Rutas R1](imagenes/07-r1-rutas.png)

![Rutas R2](imagenes/08-r2-rutas.png)

### El ISP no conoce las redes privadas

La tabla de rutas del ISP contiene únicamente las redes 200.7.1.0/30, 200.7.1.4/30 y la Loopback 8.8.8.8. No existe ninguna ruta hacia 10.7.1.0.

![Rutas ISP](imagenes/09-isp-rutas.png)

### DHCP en la LAN de usuarios

R1 entrega direcciones de la red 10.7.1.0/26, excluyendo de 10.7.1.1 a 10.7.1.10.

![Configuración DHCP](imagenes/10-r1-dhcp-config.png)

![Asignación DHCP](imagenes/11-r1-dhcp-binding.png)

![PC-usuarios](imagenes/12-pc-dhcp.png)

### NAT con sobrecarga en ambas sedes

![NAT R1](imagenes/13-r1-nat-config.png)

![ACL NAT R1](imagenes/14-r1-acl-nat.png)

El tráfico del PC hacia 8.8.8.8 sale traducido con la dirección 200.7.1.2:

![Traducciones NAT R1](imagenes/15-r1-nat-translations.png)

![NAT R2](imagenes/16-r2-nat-config.png)

El servidor sale hacia 8.8.8.8 traducido con la dirección 200.7.1.6:

![Ping del servidor a 8.8.8.8](imagenes/35-servidor-ping-internet.png)

![Traducciones NAT R2](imagenes/17-r2-nat-translations.png)

### VLAN de usuarios y Port Security

![VLAN 10](imagenes/18-sw1-vlan.png)

![Trunk hacia R1](imagenes/19-sw1-trunk.png)

El puerto Gi0/1 permite una sola dirección MAC (sticky), con violación en modo `shutdown` y contador de violaciones en cero.

![Port Security](imagenes/20-sw1-port-security.png)

![MAC aprendida](imagenes/21-sw1-port-security-mac.png)

## Objetivo 3: IKEv2 con interfaz virtual (VTI)

Parámetros de la VPN:

| Parámetro | Valor |
|---|---|
| IKEv2 proposal | PROP-0701: AES-CBC-256, SHA-256, grupo DH 14 |
| IKEv2 policy | POL-0701 |
| IKEv2 keyring | KR-0701 |
| IKEv2 profile | PROF-0701 |
| Autenticación | Llave precompartida `Itla0701` |
| Transform-set | TS-0701: ESP-AES-256 y ESP-SHA256-HMAC, modo túnel |
| IPsec profile | IPSEC-0701 |
| Interfaz | Tunnel0 con `tunnel mode ipsec ipv4` |

Configuración de R1 y R2:

![Crypto R1](imagenes/22-r1-crypto.png)

![Crypto R2](imagenes/24-r2-crypto.png)

Asociaciones de seguridad IKEv2 en estado `READY`:

![IKEv2 SA R1](imagenes/23-r1-ikev2-sa.png)

![IKEv2 SA R2](imagenes/25-r2-ikev2-sa.png)

Asociaciones IPsec activas, con paquetes encapsulados y desencapsulados sin errores:

![IPsec SA R1](imagenes/26-r1-ipsec-sa.png)

![IPsec SA R2](imagenes/27-r2-ipsec-sa.png)

## Objetivo 4: Dependencia del túnel

Con el túnel activo, el PC llega al servidor:

![Ping PC a servidor](imagenes/30-ping-pc-servidor.png)

![Traceroute con el túnel activo](imagenes/31-trace-tunel-arriba.png)

Se baja Tunnel0 en R1:

![Tunnel0 en shutdown](imagenes/32-tunel-shutdown.png)

Con el túnel abajo, el tráfico hacia 10.7.1.66 sigue la ruta por defecto hacia el ISP, que responde `host unreachable` porque no conoce las redes privadas:

![Falla con el túnel abajo](imagenes/33-ping-falla-tunel-abajo.png)

## Objetivo 5: Prueba de cifrado

La captura se realizó en el enlace ISP Fa0/0 hacia R-1 Fa0/1, con el filtro:

```
esp || (icmp && ip.addr == 8.8.8.8)
```

- **Tráfico entre sedes:** paquetes ESP entre 200.7.1.2 y 200.7.1.6. El contenido interno no es legible.
- **Tráfico hacia Internet:** ICMP en claro entre 200.7.1.2 (dirección traducida por NAT) y 8.8.8.8, con origen y destino visibles.

![Captura Wireshark en el ISP](imagenes/37-wireshark-esp-icmp.png)

## Acceso al servidor

El servidor responde en el puerto 22 con OpenSSH:

![SSH en el puerto 22](imagenes/36-ssh-puerto-22.png)

Configuración de red del servidor:

![IP del servidor](imagenes/34-servidor-ip.png)

---

## Ajuste de reenvío con CEF

Con la VPN establecida, el tráfico originado en los routers atravesaba el túnel, pero el tráfico en tránsito entre las LAN y Tunnel0 no. Las pruebas con `tcpdump` en el servidor mostraron que recibía las solicitudes y respondía por `eth0` hacia la MAC de R2, por lo que se descartaron el servidor, ARP, NAT y las rutas.

El problema se resolvió deshabilitando CEF en las interfaces de entrada hacia el túnel, lo que fuerza la conmutación por proceso:

| Router | Interfaces con `no ip route-cache cef` |
|---|---|
| R1 | Fa0/0 y Tunnel0 |
| R2 | Fa0/1 |

![Ajuste en R1](imagenes/28-r1-parche-cef.png)

![Ajuste en R2](imagenes/29-r2-parche-cef.png)

No se determinó la causa exacta. Es consistente con una limitación de la imagen IOS emulada en GNS3.

## Archivos de configuración

| Equipo | Archivo |
|---|---|
| R1 | [configs/R1-LGOMEZ-0701.txt](configs/R1-LGOMEZ-0701.txt) |
| R2 | [configs/R2-LGOMEZ-0701.txt](configs/R2-LGOMEZ-0701.txt) |
| ISP | [configs/ISP-LGOMEZ-0701.txt](configs/ISP-LGOMEZ-0701.txt) |
| SW1 | [configs/SW1-LGOMEZ-0701.txt](configs/SW1-LGOMEZ-0701.txt) |

Script de preparación del servidor: [scripts/configurar-servidor.sh](scripts/configurar-servidor.sh).

## Estructura del repositorio

```text
.
├── README.md
├── configs/
│   ├── R1-LGOMEZ-0701.txt
│   ├── R2-LGOMEZ-0701.txt
│   ├── ISP-LGOMEZ-0701.txt
│   └── SW1-LGOMEZ-0701.txt
├── imagenes/
│   ├── diagramas/
│   └── *.png
└── scripts/
    └── configurar-servidor.sh
```
