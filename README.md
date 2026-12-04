<div align="center">

# CISCO SITE-TO-SITE VPN
### Laboratorio de conectividad segura entre dos sedes

**GNS3 · Cisco IOS · IKEv2 · IPsec VTI · NAT · DHCP · Port Security**

![Estado](https://img.shields.io/badge/Proyecto-Laboratorio%20acad%C3%A9mico-0b7285?style=for-the-badge)
![Plataforma](https://img.shields.io/badge/Plataforma-GNS3-343a40?style=for-the-badge)
![Seguridad](https://img.shields.io/badge/VPN-IKEv2%20%2B%20IPsec-6741d9?style=for-the-badge)

**Autor:** Lisbeth Gómez  
**Matrícula:** 0701

</div>

---

## 1. Presentación del laboratorio

Este proyecto documenta la implementación de una red empresarial simulada con dos sedes conectadas mediante una VPN sitio a sitio. La comunicación entre ambas redes privadas se realiza mediante un túnel IPsec VTI negociado con IKEv2.

El laboratorio se desarrolla en GNS3 y utiliza routers Cisco IOS, un switch de acceso, un equipo cliente y un servidor en la sede remota. También contempla conectividad simulada hacia Internet, traducción NAT, asignación dinámica de direcciones y seguridad de puertos.

> **Alcance de esta documentación:** las direcciones y configuraciones descritas corresponden a los datos de laboratorio conocidos. Los archivos de configuración incluidos son extractos documentados, no sustituyen los archivos completos exportados desde cada equipo. Las evidencias reales y el video deben agregarse después de capturarlos.

## 2. Video de demostración

**Video del laboratorio:** `PENDIENTE: agregar enlace de YouTube o video`

Cuando el video esté publicado, sustituye el texto anterior por el enlace correspondiente.

## 3. Objetivos

- Configurar el direccionamiento IP de las dos sedes.
- Proporcionar conectividad de salida simulada mediante rutas por defecto y NAT.
- Configurar DHCP para los usuarios de la sede 1.
- Implementar VLAN 10 y seguridad de puertos en el switch de acceso.
- Establecer una VPN sitio a sitio con IKEv2 e IPsec VTI.
- Verificar el estado de las asociaciones de seguridad y del túnel.
- Comprobar el encaminamiento entre las redes privadas.
- Documentar la inspección del tráfico cifrado y no cifrado mediante Wireshark.

## 4. Topología de red

La topología contiene dos routers de sede conectados a un router ISP. R1 atiende la LAN de usuarios y R2 atiende la LAN del servidor. El túnel lógico IPsec VTI conecta las redes privadas a través de la infraestructura WAN simulada.

![Topología lógica del laboratorio](diagramas/topologia.svg)

### Equipos y función

| Equipo | Función |
|---|---|
| R1-LGOMEZ-0701 | Router de la sede de usuarios; DHCP, NAT y extremo VPN |
| R2-LGOMEZ-0701 | Router de la sede del servidor; NAT y extremo VPN |
| ISP | Simulación de red pública e Internet |
| SW1-LGOMEZ-0701 | Conmutación de usuarios, VLAN 10 y Port Security |
| PC-usuarios | Cliente conectado a la VLAN 10 |
| WEB-Server | Servidor de la LAN remota |

## 5. Plan de direccionamiento

| Segmento / interfaz | Dirección | Máscara | Uso |
|---|---:|---:|---|
| R1 Fa0/1 | 200.7.1.2 | /30 | WAN hacia ISP |
| ISP lado R1 | 200.7.1.1 | /30 | Gateway WAN de R1 |
| R2 Fa0/0 | 200.7.1.6 | /30 | WAN hacia ISP |
| ISP lado R2 | 200.7.1.5 | /30 | Gateway WAN de R2 |
| R1 Fa0/0.10 | 10.7.1.1 | /26 | Gateway VLAN 10 |
| PC-usuarios | 10.7.1.11 | /26 | Dirección obtenida por DHCP |
| R2 Fa0/1 | 10.7.1.65 | /27 | Gateway LAN del servidor |
| WEB-Server | 10.7.1.66 | /27 | Servidor |
| R1 Tunnel0 | 10.7.1.97 | /30 | Extremo VPN sede 1 |
| R2 Tunnel0 | 10.7.1.98 | /30 | Extremo VPN sede 2 |
| ISP Loopback0 | 8.8.8.8 | /32 | Destino de prueba de Internet simulado |

**Nota:** `8.8.8.8` es una Loopback configurada en el router ISP para representar un destino de Internet dentro de GNS3; no debe interpretarse como una conexión real al servicio DNS público de Google.

## 6. Requisitos implementados y validación

| Requisito | Implementación | Evidencia |
|---|---|---|
| Direccionamiento y nombres | Direcciones basadas en matrícula y hostnames identificados | `evidencias/01-topologia.png` |
| Conectividad base | Interfaces WAN/LAN y rutas por defecto | `evidencias/02-interfaces-rutas.png` |
| NAT | Sobrecarga NAT en R1 y R2 | `evidencias/03-nat.png` |
| DHCP | Pool `USUARIOS` en R1 para `10.7.1.0/26` | `evidencias/04-dhcp.png` |
| VLAN 10 | Subinterfaz 802.1Q y puerto de acceso | `evidencias/05-vlan.png` |
| Port Security | Máximo una MAC, sticky y violación shutdown | `evidencias/06-port-security.png` |
| IKEv2 | Propuesta, política, keyring y perfil | `evidencias/07-ikev2.png` |
| IPsec VTI | Tunnel0 protegido por perfil IPsec | `evidencias/08-tunel-ipsec.png` |
| Rutas privadas | Rutas estáticas hacia la LAN remota | `evidencias/09-rutas-vpn.png` |
| Captura de tráfico | Comparación de tráfico cifrado y tráfico de prueba | `evidencias/10-wireshark.png` |

**Estado de las pruebas:** el túnel aparece `up/up`, IKEv2 se ha observado en estado `READY` e IPsec en estado `ACTIVE`. La conectividad extremo a extremo desde la LAN de usuarios hacia el servidor todavía requiere validación final; no se presenta como completada mientras el ping de prueba siga fallando.

## 7. Diseño de la VPN

La VPN utiliza una interfaz Tunnel0 en cada router y el modo `ipsec ipv4`. El perfil IPsec aplicado a la interfaz protege el tráfico que circula por el túnel.

Parámetros conocidos:

| Parámetro | Valor |
|---|---|
| Tecnología | IKEv2 / IPsec |
| Tipo de túnel | VTI |
| Cifrado | AES-256-CBC |
| Integridad | SHA-256 |
| Grupo Diffie-Hellman | 14 |
| Autenticación | PSK |
| Perfil IPsec | `IPSEC-0701` |
| Clave configurada en el laboratorio | `Itla0701` |

> La clave precompartida se documenta aquí únicamente porque forma parte de los parámetros de esta práctica. En un proyecto real, no se debe publicar una PSK en un repositorio público. Si el repositorio será público, reemplaza este valor por `[PSK OMITIDA]` y elimina la clave de los archivos antes de subirlos.

## 8. Funcionamiento de la configuración

### 8.1 Sede de usuarios — R1

R1 proporciona el gateway de la VLAN 10 mediante la subinterfaz `FastEthernet0/0.10`. El servicio DHCP asigna direcciones a los clientes de la red `10.7.1.0/26`. La interfaz WAN conecta con el ISP y se utiliza para la traducción NAT de salida.

### 8.2 Sede del servidor — R2

R2 conecta la LAN `10.7.1.64/27`, donde se encuentra el servidor `10.7.1.66`. La interfaz WAN conecta con el ISP y proporciona NAT para la salida de esa sede.

### 8.3 Túnel entre sedes

Tunnel0 utiliza las direcciones `10.7.1.97/30` y `10.7.1.98/30`. Las rutas estáticas dirigen el tráfico destinado a la LAN remota hacia el extremo correspondiente del túnel.

### 8.4 Switch de acceso

SW1 transporta la VLAN 10 hacia R1 y conecta el equipo cliente mediante un puerto de acceso. Port Security limita el puerto a una dirección MAC segura aprendida mediante sticky.

## 9. Configuraciones de los equipos

Los archivos de `configs/` contienen extractos de referencia basados en los parámetros conocidos del laboratorio. Para la entrega final, agrega también la configuración completa exportada de cada equipo y verifica que coincida con el estado final de GNS3.

- [R1 — Sede de usuarios](configs/R1-LGOMEZ-0701.txt)
- [R2 — Sede del servidor](configs/R2-LGOMEZ-0701.txt)
- [ISP — Red pública simulada](configs/ISP.txt)
- [SW1 — Switch de acceso](configs/SW1-LGOMEZ-0701.txt)

## 10. Evidencias del laboratorio

Las capturas deben ser imágenes reales tomadas de GNS3, la consola de los equipos, el cliente o Wireshark. No se incluyen capturas ficticias.

| N.º | Nombre sugerido | Contenido que debe demostrar |
|---:|---|---|
| 01 | `01-topologia.png` | Topología completa y nombres de los equipos |
| 02 | `02-interfaces-rutas.png` | Interfaces y rutas principales |
| 03 | `03-nat.png` | Configuración y traducciones NAT |
| 04 | `04-dhcp.png` | Pool DHCP y dirección obtenida por el cliente |
| 05 | `05-vlan.png` | VLAN 10 y puertos del switch |
| 06 | `06-port-security.png` | Estado de Port Security |
| 07 | `07-ikev2.png` | Estado de la negociación IKEv2 |
| 08 | `08-tunel-ipsec.png` | Tunnel0 e IPsec SA |
| 09 | `09-rutas-vpn.png` | Rutas hacia las LAN remotas |
| 10 | `10-wireshark.png` | Paquetes ESP y tráfico de prueba observado |

Guarda las capturas en `evidencias/` con esos nombres para mantener las referencias del documento.

## 11. Validación técnica

Comandos de consulta utilizados durante la validación:

```text
show ip interface brief
show ip route
show ip cef 10.7.1.64 255.255.255.224
show ip cef 10.7.1.0 255.255.255.192
show ip nat statistics
show ip nat translations
show crypto ikev2 sa
show crypto ipsec sa
show interfaces Tunnel0
show port-security interface GigabitEthernet0/1
```

Los resultados deben capturarse después de la última configuración y adjuntarse como evidencias. No se deben presentar resultados históricos como si fueran la validación final.

## 12. Captura con Wireshark

La evidencia de Wireshark debe obtenerse en el segmento WAN del laboratorio. La documentación debe distinguir:

- **Tráfico entre sedes:** paquetes protegidos por IPsec, visibles como ESP o según la encapsulación observada.
- **Tráfico de prueba no protegido:** comunicación de prueba hacia el destino simulado de Internet, si se observa en texto claro.

Incluye una captura donde se identifiquen las direcciones públicas de los extremos y otra donde se aprecie el tráfico de prueba. Describe únicamente lo que muestre la captura real.

## 13. Conclusión

El laboratorio integra conectividad de dos sedes, segmentación de usuarios, servicios de direccionamiento, traducción NAT y un túnel IPsec basado en IKEv2. La documentación reúne la arquitectura, los parámetros, las configuraciones y las evidencias necesarias para explicar el diseño y evaluar su funcionamiento.

La conclusión definitiva sobre conectividad entre las LAN debe actualizarse cuando se complete y capture la prueba extremo a extremo.

---

<div align="center">

**CISCO NETWORK SECURITY LAB · GNS3 · 2026**

*Documentación académica — Lisbeth Gómez · 0701*

</div>
