#
# Cookbook:: chef_wordpress
# Recipe:: default
#
# Receta principal (orquestadora) que despliega la pila LAMP completa
# (Apache, PHP, MySQL) e instala y configura WordPress listo para usar.

# Actualiza la caché de paquetes APT en sistemas Debian/Ubuntu
apt_update 'update_apt_cache' do
  frequency 86_400
  action :periodic
  only_if { platform_family?('debian') }
end

# Inclusión ordenada de las recetas modulares del cookbook
include_recipe 'chef_wordpress::apache'
include_recipe 'chef_wordpress::php'
include_recipe 'chef_wordpress::mysql'
include_recipe 'chef_wordpress::wordpress'
