#
# Cookbook:: chef_wordpress
# Recipe:: php
#
# Instala PHP y las extensiones requeridas por WordPress según la plataforma.
# En sistemas RHEL/CentOS/AlmaLinux habilita además el servicio php-fpm.

apache_svc = node['wordpress']['apache']['service']

# Busca o declara el servicio de Apache sin duplicar recursos si esta receta se prueba de forma aislada
find_resource(:service, apache_svc) do
  supports status: true, restart: true, reload: true
  action :nothing
end

# Instala PHP y todas las extensiones necesarias para WordPress y la conexión con MySQL
node['wordpress']['php']['packages'].each do |php_pkg|
  package php_pkg do
    action :install
    notifies :restart, "service[#{apache_svc}]", :delayed
  end
end

# En RHEL/CentOS/AlmaLinux 9, Apache (httpd) procesa PHP mediante php-fpm
if platform_family?('rhel', 'fedora')
  service 'php-fpm' do
    supports status: true, restart: true, reload: true
    action [:enable, :start]
  end
end
