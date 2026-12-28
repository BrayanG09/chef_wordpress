#
# Cookbook:: chef_wordpress
# Spec:: php

require 'spec_helper'

# PU-03 (Prueba Unitaria): Verificar que la receta de PHP instala el paquete base
# de PHP y el conector con MySQL correspondiente a cada plataforma.

describe 'chef_wordpress::php' do
    # Contexto para Ubuntu 22.04
    context 'Cuando todos los atributos son por defecto en Ubuntu 22.04' do
        platform 'ubuntu', '22.04'

        # PU-03 (Prueba Unitaria): Verificar que la receta converge sin errores
        it 'converge sin errores' do
            expect { chef_run }.to_not raise_error
        end

        # PU-03 (Prueba Unitaria): Verificar que la receta instala el paquete php
        it 'instala el paquete base de PHP' do
            expect(chef_run).to install_package('php')
        end

        # PU-03 (Prueba Unitaria): Verificar que la receta instala el conector con MySQL
        it 'instala el conector de PHP con MySQL' do
            expect(chef_run).to install_package('php-mysql')
        end

        # PU-03 (Prueba Unitaria): Verificar que la receta no habilita ni inicia el servicio php-fpm en Ubuntu 22.04
        it 'no habilita ni inicia el servicio php-fpm en Ubuntu 22.04' do
            expect(chef_run).to_not enable_service('php-fpm')
            expect(chef_run).to_not start_service('php-fpm')
        end
    end

    # Contexto para AlmaLinux 9 (CentOS/RHEL)
    context 'Cuando todos los atributos son por defecto en AlmaLinux 9 (CentOS/RHEL)' do
        platform 'almalinux', '9'

        # PU-03 (Prueba Unitaria): Verificar que la receta converge sin errores
        it 'converge sin errores' do
            expect { chef_run }.to_not raise_error
        end

        # PU-03 (Prueba Unitaria): Verificar que la receta instala el paquete php
        it 'instala el paquete base de PHP' do
            expect(chef_run).to install_package('php')
        end

        # PU-03 (Prueba Unitaria): Verificar que la receta instala el conector con MySQL
        it 'instala el conector de PHP con MySQL' do
            expect(chef_run).to install_package('php-mysqlnd')
        end

        # PU-03 (Prueba Unitaria): Verificar que la receta habilita e inicia el servicio php-fpm
        it 'habilita e inicia el servicio php-fpm en AlmaLinux 9 (CentOS/RHEL)' do
            expect(chef_run).to enable_service('php-fpm')
            expect(chef_run).to start_service('php-fpm')
        end
    end
end