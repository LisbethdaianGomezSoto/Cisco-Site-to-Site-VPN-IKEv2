<div align="center">

<img src="assets/banner.svg" alt="Lab Cisco VPN IKEv2 GNS3" width="100%">

# LABORATORIO CISCO — VPN SITE-TO-SITE IPsec IKEv2

**Lisbeth Gómez · Matrícula 2025-0701**

[Topología](#topología) · [Direccionamiento](#plan-de-direccionamiento) · [Implementación](#implementación) · [Evidencias](#evidencias) · [Configuraciones](#configuraciones)

**Video de demostración:** `PEGAR_AQUÍ_EL_ENLACE_DEL_VIDEO`

</div>

---

## Propósito del laboratorio

Diseñar, configurar y validar una red de dos sedes conectadas mediante una VPN Site-to-Site IPsec con IKEv2 y una interfaz virtual de túnel (VTI), utilizando GNS3 y equipos Cisco IOS.

El laboratorio integra direccionamiento IPv4, conectividad entre LAN, rutas por defecto, NAT/PAT en ambas sedes, DHCP para la red de usuarios, segmentación mediante VLAN, Port Security en el switch y un servidor WEB con servicios HTTP, HTTPS y SSH. También se verifica que la comunicación entre sedes dependa del túnel IPsec y se compara el tráfico cifrado ESP con el tráfico ICMP hacia la red externa simulada.

## Topología

![Diagrama de topología general](diagramas/01-topologia-general.svg)

### Componentes

- **R1-LGOMEZ-0701:** router de la sede de usuarios; DHCP, NAT/PAT, ruta por defecto y extremo VTI.
- **SW1-LGOMEZ-0701:** VLAN 10 para usuarios, enlace trunk hacia R1 y Port Security en el puerto de acceso.
- **R2-LGOMEZ-0701:** router de la sede del servidor; NAT/PAT, ruta por defecto y extremo VTI.
- **ISP-LGOMEZ-0701:** red de tránsito entre los routers y Loopback `8.8.8.8/32` para simular Internet. No contiene rutas hacia las LAN privadas.
- **PC-usuarios:** cliente VPCS que obtiene su dirección mediante DHCP.
- **Servidor WEB Ubuntu 22.04:** dirección `10.7.1.66/27`, gateway `10.7.1.65`; servicios SSH, HTTP y HTTPS.

## Plan de direccionamiento

| Equipo / interfaz | Dirección | Máscara / prefijo | Función |
|---|---:|---:|---|
| R1 Fa0/0.10 | 10.7.1.1 | /26 | Gateway VLAN 10 y DHCP |
| PC-usuarios | DHCP: 10.7.1.11 (observada) | /26 | LAN usuarios |
| R1 Fa0/1 | 200.7.1.2 | /30 | WAN hacia ISP |
| ISP Fa0/0 | 200.7.1.1 | /30 | WAN hacia R1 |
| ISP Fa0/1 | 200.7.1.5 | /30 | WAN hacia R2 |
| R2 Fa0/0 | 200.7.1.6 | /30 | WAN hacia ISP |
| R2 Fa0/1 | 10.7.1.65 | /27 | Gateway LAN servidor |
| Servidor WEB eth0 | 10.7.1.66 | /27 | Servidor WEB |
| R1 Tunnel0 | 10.7.1.97 | /30 | Extremo VTI |
| R2 Tunnel0 | 10.7.1.98 | /30 | Extremo VTI |
| ISP Loopback0 | 8.8.8.8 | /32 | Simulación de Internet |

> `8.8.8.8` es una Loopback del router ISP dentro de GNS3. En este laboratorio representa un destino externo simulado; no significa que el tráfico esté saliendo a Internet público.

## Implementación

### 1. Direccionamiento y conectividad base

Se asignaron direcciones basadas en la matrícula y hostnames identificables. La topología GNS3 debe mostrar el nombre de la estudiante y la matrícula.

### 2. Base de Internet: rutas, NAT, DHCP y seguridad de acceso

- Ruta por defecto desde R1 hacia `200.7.1.1`.
- Ruta por defecto desde R2 hacia `200.7.1.5`.
- NAT/PAT en R1 para `10.7.1.0/26`.
- NAT/PAT en R2 para `10.7.1.64/27`.
- DHCP en R1 para la LAN de usuarios, excluyendo `10.7.1.1–10.7.1.10`.
- VLAN 10 para usuarios, trunk 802.1Q hacia R1 y Port Security sticky en SW1 Gi0/1.
- El ISP mantiene sus redes WAN conectadas y la Loopback de prueba; no se agregan rutas a las LAN privadas.

### 3. VPN IKEv2 con VTI

La VPN se implementó mediante `Tunnel0` en ambos routers, protegida con un perfil IPsec e IKEv2.

| Parámetro | Valor |
|---|---|
| Cifrado IKEv2 | AES-CBC-256 |
| Integridad IKEv2 | SHA-256 |
| Grupo Diffie-Hellman | 14 |
| Autenticación | Clave precompartida |
| Transform-set IPsec | ESP-AES-256 / SHA-256-HMAC |
| R1 Tunnel0 | 10.7.1.97/30 |
| R2 Tunnel0 | 10.7.1.98/30 |

La clave precompartida se ha omitido de los archivos públicos por seguridad. Debe configurarse localmente en ambos routers con el mismo valor exigido por la práctica.

![Diagrama de negociación y túnel VPN](diagramas/02-flujo-vpn-ikev2.svg)

### 4. Dependencia del túnel

La comunicación entre el PC de usuarios y el servidor remoto se valida con el túnel activo. Luego se deshabilita temporalmente `Tunnel0` en R1 y se repite la prueba para demostrar la interrupción. Finalmente, se restaura la interfaz y se confirma la recuperación.

### 5. Prueba de cifrado con Wireshark

La captura se realiza en el enlace entre R1 y el ISP. Se genera tráfico hacia el servidor de la otra sede y hacia la Loopback `8.8.8.8`.

Filtro combinado:

```wireshark
esp || (icmp && ip.addr == 8.8.8.8)
```

- **ESP:** tráfico protegido por IPsec entre las direcciones WAN `200.7.1.2` y `200.7.1.6`.
- **ICMP hacia 8.8.8.8:** tráfico de prueba hacia la red externa simulada por el ISP.

![Diagrama de flujo NAT e Internet](diagramas/03-flujo-nat-internet.svg)

## Evidencias

Las capturas deben guardarse en `evidencias/` con los nombres indicados. El README ya incluye los diagramas de arquitectura; las capturas de ejecución deben añadirse desde GNS3, las consolas y Wireshark. **No se han fabricado capturas de consola ni resultados de Wireshark.**

| Archivo | Evidencia requerida |
|---|---|
| `01-topologia-GNS3.png` | Topología completa con nombre y matrícula |
| `02-direccionamiento.png` | Interfaces y direccionamiento de los equipos |
| `03-nat-dhcp.png` | DHCP binding, NAT translations y estadísticas |
| `04-vlan-port-security.png` | VLAN 10, trunk y Port Security |
| `05-vpn-ikev2.png` | IKEv2 SA y Tunnel0 up/up |
| `06-ipsec-sa.png` | IPsec SA y contadores de paquetes |
| `07-dependencia-tunel.png` | Ping exitoso, falla con túnel apagado y recuperación |
| `08-wireshark.png` | ESP entre sedes y tráfico ICMP hacia ISP |

Cuando se agreguen las capturas, se pueden mostrar aquí usando, por ejemplo:

```markdown
![Prueba NAT y DHCP](evidencias/03-nat-dhcp.png)
```

## Configuraciones

Los archivos de configuración de los equipos están en [`configs/`](configs/):

- [R1-LGOMEZ-0701](configs/R1-LGOMEZ-0701.txt)
- [R2-LGOMEZ-0701](configs/R2-LGOMEZ-0701.txt)
- [ISP-LGOMEZ-0701](configs/ISP-LGOMEZ-0701.txt)
- [SW1-LGOMEZ-0701](configs/SW1-LGOMEZ-0701.txt)

La configuración del servidor Ubuntu y su script de preparación están en [`server/`](server/).

## Comandos principales de validación

```cisco
show ip interface brief
show ip route
show ip dhcp binding
show ip dhcp pool
show ip nat translations
show ip nat statistics
show crypto ikev2 sa
show crypto ipsec sa
show interface tunnel0
```

En SW1:

```cisco
show vlan brief
show interfaces trunk
show port-security interface gi0/1
```

En Ubuntu:

```bash
ip addr
ip route
ss -tlnp | grep -E ':22|:80|:443'
```

## Estructura del repositorio

```text
Lab_Cisco_VPN_IKEv2_GNS3/
├── README.md
├── LICENSE
├── .gitignore
├── assets/
│   └── banner.svg
├── configs/
│   ├── R1-LGOMEZ-0701.txt
│   ├── R2-LGOMEZ-0701.txt
│   ├── ISP-LGOMEZ-0701.txt
│   └── SW1-LGOMEZ-0701.txt
├── diagramas/
│   ├── 01-topologia-general.svg
│   ├── 02-flujo-vpn-ikev2.svg
│   └── 03-flujo-nat-internet.svg
├── evidencias/
└── server/
    ├── servidor-web.md
    └── configurar-servidor.sh
```

## Nota de seguridad y alcance

Este proyecto es un laboratorio académico en GNS3. Antes de publicar, revisa que no haya contraseñas, claves precompartidas, llaves privadas, tokens ni datos de acceso. Los archivos R1 y R2 de este repositorio tienen la PSK reemplazada por un marcador. La configuración original funcional debe mantenerse en un lugar privado.

---

<div align="center">

**LABORATORIO ACADÉMICO · GNS3 · CISCO IOS · IPsec IKEv2**

Lisbeth Gómez · 2025-0701

</div>
