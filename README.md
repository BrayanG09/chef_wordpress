# Cookbook `chef_wordpress

Automatización completa con **Chef** para instalar y configurar un servidor **WordPress** (Apache + PHP + MySQL) listo para usar sobre una máquina virtual gestionada con **Vagrant**. Al finalizar el aprovisionamiento, el primer blog queda operativo de inmediato sin pasar por el asistente manual de instalación.

Soporta sistemas basados en **Ubuntu** (`ubuntu-22.04`) y **CentOS/RHEL** (`almalinux-9`).

## Requisitos previos

Antes de empezar, asegúrate de tener instalado en tu equipo:

- **VirtualBox**
- **Vagrant** (v2.3 o superior)
- **Chef Workstation** (incluye `chef`, `rspec`/ChefSpec, `kitchen` e `inspec`)

> **Nota Usuarios de Windows:** Ejecutar los comandos desde **PowerShell**. Si se usa Git Bash, añadir `.bat` a los comandos de Chef (`chef.bat`, `kitchen.bat`).

---

---

## Cómo levantar el servidor WordPress

Tenemos **dos opciones** para levantar el servidor y ver el blog funcionando en tu navegador:

### Opción A: Usando Vagrant directamente (rápido para ver el blog)

1. Abre una terminal en la carpeta `chef_wordpress`.
2. Levanta y aprovisiona la máquina virtual:
   ```powershell
   vagrant up
   ```
3. Cuando termine, abre tu navegador y entra a:
   - **Blog:** `http://localhost:8080` (o `http://192.168.33.40`)
   - **Panel de administración:** `http://localhost:8080/wp-admin`
4. Para apagar o eliminar la máquina al terminar:
   ```powershell
   vagrant halt      # Apagar
   vagrant destroy   # Eliminar por completo
   ```

### Opción B: Usando Test Kitchen (Ubuntu y AlmaLinux/CentOS)

Test Kitchen crea las máquinas virtuales con Vagrant automáticamente para ambos sistemas operativos:

```powershell
# 1. Ver las instancias disponibles (default-ubuntu-2204 y default-almalinux-9)
kitchen list

# 2. Crear y aprovisionar la instancia de Ubuntu 22.04
kitchen converge default-ubuntu-2204

# 3. Crear y aprovisionar la instancia de AlmaLinux 9 (basado en CentOS/RHEL)
kitchen converge default-almalinux-9
```

Una vez aprovisionadas, puedes abrir el blog directamente en tu navegador:
- **Ubuntu 22.04:** `http://localhost:8080`
- **AlmaLinux 9:** `http://localhost:8081`

---

## Credenciales por defecto (entorno de pruebas)

| Servicio | Dato | Valor por defecto |
| :--- | :--- | :--- |
| **WordPress Admin** | Usuario | `admin` |
| **WordPress Admin** | Contraseña | `AdminWp2026!` |
| **WordPress Sitio** | Título del blog | `Blog WordPress - Grupo 9 UNIR` |
| **MySQL** | Base de datos | `wordpress_db` |
| **MySQL** | Usuario / Contraseña | `wp_user` / `WpSecurePass2026!` |

*(Todos estos valores se pueden personalizar en `attributes/default.rb`).*
---

## Cómo ejecutar las pruebas

### 1. Pruebas unitarias (ChefSpec)
Se ejecutan en segundos en memoria sin necesidad de levantar máquinas virtuales:

```powershell
chef exec rspec --format documentation
```

### 2. Pruebas de integración (Test Kitchen + InSpec)
Validan el cookbook sobre máquinas virtuales reales de **Ubuntu 22.04** y **AlmaLinux 9**:

```powershell
# Ejecutar pruebas sobre una instancia ya levantada
kitchen verify default-ubuntu-2204
kitchen verify default-almalinux-9

# Ciclo completo automático (crear -> aprovisionar -> probar -> destruir)
kitchen test default-ubuntu-2204
kitchen test default-almalinux-9
```
