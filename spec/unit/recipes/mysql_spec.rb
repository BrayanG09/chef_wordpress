#
# Cookbook:: chef_wordpress
# Spec:: mysql

require 'spec_helper'

# PU-04 (Prueba Unitaria): Verificar que la receta de MySQL instala el servidor
# de base de datos y habilita e inicia el servicio correspondiente a cada plataforma.

describe 'chef_wordpress::mysql' do
  # Contexto para Ubuntu 22.04
  context 'Cuando todos los atributos son por defecto en Ubuntu 22.04' do
    platform 'ubuntu', '22.04'

    # PU-04 (Prueba Unitaria): Verificar que la receta converge sin errores
    it 'converge sin errores' do
      expect { chef_run }.to_not raise_error
    end

    # PU-04 (Prueba Unitaria): Verificar que la receta instala el servidor de MySQL
    it 'instala el servidor de base de datos MySQL en Ubuntu 22.04' do
      expect(chef_run).to install_package('mysql-server')
    end

    # PU-04 (Prueba Unitaria): Verificar que la receta habilita e inicia el servicio mysql
    it 'habilita e inicia el servicio mysql en Ubuntu 22.04' do
      expect(chef_run).to enable_service('mysql')
      expect(chef_run).to start_service('mysql')
    end
  end

  # Contexto para AlmaLinux 9 (CentOS/RHEL)
  context 'Cuando todos los atributos son por defecto en AlmaLinux 9 (CentOS/RHEL)' do
    platform 'almalinux', '9'

    # PU-04 (Prueba Unitaria): Verificar que la receta converge sin errores
    it 'converge sin errores' do
      expect { chef_run }.to_not raise_error
    end

    # PU-04 (Prueba Unitaria): Verificar que la receta instala el servidor de MySQL
    it 'instala el servidor de base de datos MySQL en AlmaLinux 9 (CentOS/RHEL)' do
      expect(chef_run).to install_package('mysql-server')
    end

    # PU-04 (Prueba Unitaria): Verificar que la receta habilita e inicia el servicio mysqld
    it 'habilita e inicia el servicio mysqld en AlmaLinux 9 (CentOS/RHEL)' do
      expect(chef_run).to enable_service('mysqld')
      expect(chef_run).to start_service('mysqld')
    end
  end
end