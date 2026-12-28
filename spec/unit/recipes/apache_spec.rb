#
# Cookbook:: chef_wordpress
# Spec:: apache

require 'spec_helper'

# PU-02 (Prueba Unitaria): Verificar que la receta de Apache instala el servidor web
# correspondiente a cada sistema operativo, genera la configuración del VirtualHost
# de WordPress y habilita e inicia el servicio

describe 'chef_wordpress::apache' do
    # Contexto para Ubuntu 22.04
    context 'Cuando todos los atributos son por defecto en Ubuntu 22.04' do
        platform 'ubuntu', '22.04'

        # PU-02 (Prueba Unitaria): Verificar que la receta converge sin errores
        it 'converge sin errores' do
            expect { chef_run }.to_not raise_error
        end

        # PU-02 (Prueba Unitaria): Verificar que la receta instala el paquete apache2
        it 'instala el paquete apache2' do
            expect(chef_run).to install_package('apache2')
        end

        # PU-02 (Prueba Unitaria): Verificar que la receta genera la configuración del VirtualHost de WordPress
        it 'genera la configuración del VirtualHost de WordPress' do
            expect(chef_run).to create_template('/etc/apache2/sites-available/wordpress.conf').with(
                source: 'wordpress.conf.erb',
                owner: 'root',
                group: 'root',
                mode: '0644'
            )
        end

        # PU-02 (Prueba Unitaria): Verificar que la receta habilita e inicia el servicio apache2
        it 'habilita e inicia el servicio apache2' do
            expect(chef_run).to enable_service('apache2')
            expect(chef_run).to start_service('apache2')
        end
    end
    
    # Contexto para AlmaLinux 9 (CentOS/RHEL)
    context 'Cuando todos los atributos son por defecto en AlmaLinux 9 (CentOS/RHEL)' do
        platform 'almalinux', '9'

        # PU-02 (Prueba Unitaria): Verificar que la receta converge sin errores
        it 'converge sin errores' do
            expect { chef_run }.to_not raise_error
        end

        # PU-02 (Prueba Unitaria): Verificar que la receta instala el paquete httpd
        it 'instala el paquete httpd' do
            expect(chef_run).to install_package('httpd')
        end

        # PU-02 (Prueba Unitaria): Verificar que la receta genera la configuración del VirtualHost de WordPress
        it 'genera la configuración del VirtualHost de WordPress' do
            expect(chef_run).to create_template('/etc/httpd/conf.d/wordpress.conf').with(
                source: 'wordpress.conf.erb',
                owner: 'root',
                group: 'root',
                mode: '0644'
            )
        end

        # PU-02 (Prueba Unitaria): Verificar que la receta habilita e inicia el servicio httpd
        it 'habilita e inicia el servicio httpd' do
            expect(chef_run).to enable_service('httpd')
            expect(chef_run).to start_service('httpd')
        end
    end
end