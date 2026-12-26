# Metadatos del cookbook de WordPress para el Grupo 9 (UNIR)
name 'chef_wordpress'
maintainer 'Grupo 9 - UNIR (Brayan Alvarez, Rafael Bautista, Luis Tafur, Nayeli Secaira)'
maintainer_email 'grupo9@unir.example.com'
license 'All Rights Reserved'
description 'Installs and configures a ready-to-use WordPress server with Apache, PHP, and MySQL'
version '0.1.0'
chef_version '>= 16.0'

# Plataformas soportadas (familias Debian/Ubuntu y RHEL/CentOS/AlmaLinux)
supports 'ubuntu', '>= 20.04'
supports 'centos', '>= 8.0'
supports 'almalinux', '>= 8.0'
supports 'redhat', '>= 8.0'
