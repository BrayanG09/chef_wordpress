#
# Cookbook:: chef_wordpress
# Spec:: default

require 'spec_helper'

# (Prueba Unitaria) Verificar que la receta principal funcione sin errores
# e incluya las recetas de Apache, PHP, MySQL y WordPress tanto en Ubuntu
# como en AlmaLinux/CentOS.
describe 'chef_wordpress::default' do
  before do
    stub_command('/usr/local/bin/wp core is-installed --path=/var/www/wordpress --allow-root').and_return(false)
  end

  context 'Cuando todos los atributos son por defecto en Ubuntu 22.04' do
    platform 'ubuntu', '22.04'

    it 'converge sin errores' do
      expect { chef_run }.to_not raise_error
    end

    it 'actualiza la caché de paquetes APT' do
      expect(chef_run).to periodic_apt_update('update_apt_cache')
    end

    it 'incluye las recetas de Apache, PHP, MySQL y WordPress' do
      expect(chef_run).to include_recipe('chef_wordpress::apache')
      expect(chef_run).to include_recipe('chef_wordpress::php')
      expect(chef_run).to include_recipe('chef_wordpress::mysql')
      expect(chef_run).to include_recipe('chef_wordpress::wordpress')
    end
  end

  context 'Cuando todos los atributos son por defecto en AlmaLinux 9 (CentOS/RHEL)' do
    platform 'almalinux', '9'

    it 'converge sin errores' do
      expect { chef_run }.to_not raise_error
    end

    it 'no ejecuta apt_update en familia RHEL' do
      expect(chef_run).to_not periodic_apt_update('update_apt_cache')
    end

    it 'incluye las recetas de Apache, PHP, MySQL y WordPress' do
      expect(chef_run).to include_recipe('chef_wordpress::apache')
      expect(chef_run).to include_recipe('chef_wordpress::php')
      expect(chef_run).to include_recipe('chef_wordpress::mysql')
      expect(chef_run).to include_recipe('chef_wordpress::wordpress')
    end
  end
end
