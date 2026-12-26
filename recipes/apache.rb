#
# Cookbook:: chef_wordpress
# Recipe:: apache
#
# Instala y configura el servidor web Apache (apache2 en Ubuntu / httpd en CentOS-AlmaLinux)
# con un VirtualHost dedicado para servir WordPress directamente en el puerto 80.

apache_pkg = node['wordpress']['apache']['package']
apache_svc = node['wordpress']['apache']['service']
apache_user = node['wordpress']['apache']['user']
apache_group = node['wordpress']['apache']['group']
vhost_dir = node['wordpress']['apache']['vhost_dir']
doc_root = node['wordpress']['document_root']

# Instala el paquete del servidor web Apache correspondiente a la plataforma
package apache_pkg do
  action :install
end

# Crea el directorio raíz de WordPress con los permisos del usuario web
directory doc_root do
  owner apache_user
  group apache_group
  mode '0755'
  recursive true
  action :create
end

# Configuración específica para Debian/Ubuntu
if platform_family?('debian')
  # Habilita el módulo mod_rewrite requerido por los enlaces permanentes de WordPress
  execute 'enable_apache_rewrite' do
    command 'a2enmod rewrite'
    not_if { ::File.exist?('/etc/apache2/mods-enabled/rewrite.load') }
    notifies :restart, "service[#{apache_svc}]", :delayed
  end

  # Deshabilita el sitio por defecto de Apache para que WordPress responda en el puerto 80
  execute 'disable_default_apache_site' do
    command 'a2dissite 000-default.conf'
    only_if { ::File.exist?('/etc/apache2/sites-enabled/000-default.conf') } # Lo deshabilita solo si existe
    notifies :reload, "service[#{apache_svc}]", :delayed
  end
end

# Configuración específica para RHEL/CentOS/AlmaLinux
if platform_family?('rhel', 'fedora')
  # Elimina la página de bienvenida por defecto de Apache para evitar conflictos con WordPress
  file '/etc/httpd/conf.d/welcome.conf' do
    action :delete
    notifies :reload, "service[#{apache_svc}]", :delayed
  end

  # Permite a Apache conectarse a MySQL cuando SELinux está en modo Enforcing
  execute 'allow_apache_selinux_db_connect' do
    command 'setsebool -P httpd_can_network_connect_db 1'
    only_if { ::File.exist?('/sys/fs/selinux/enforce') && ::File.read('/sys/fs/selinux/enforce').strip == '1' }
  end

  # Abre el puerto HTTP (80) en firewalld si el servicio de firewall está activo
  execute 'open_firewall_http' do
    command 'firewall-cmd --state >/dev/null 2>&1 && (firewall-cmd --list-services | grep -qw http || (firewall-cmd --permanent --add-service=http && firewall-cmd --reload)) || true'
    only_if { ::File.exist?('/usr/bin/firewall-cmd') }
  end
end

# Despliega la plantilla del VirtualHost de WordPress
template "#{vhost_dir}/wordpress.conf" do
  source 'wordpress.conf.erb'
  owner 'root'
  group 'root'
  mode '0644'
  variables(
    admin_email: node['wordpress']['site']['admin_email'],
    document_root: doc_root,
    log_dir: node['wordpress']['apache']['log_dir']
  )
  notifies :restart, "service[#{apache_svc}]", :delayed
end

# Habilita el VirtualHost de WordPress en Debian/Ubuntu
execute 'enable_wordpress_apache_site' do
  command 'a2ensite wordpress.conf'
  only_if { platform_family?('debian') }
  not_if { ::File.exist?('/etc/apache2/sites-enabled/wordpress.conf') }
  notifies :restart, "service[#{apache_svc}]", :delayed
end

# Habilita en el arranque e inicia el servicio de Apache
service apache_svc do
  supports status: true, restart: true, reload: true
  action [:enable, :start]
end
