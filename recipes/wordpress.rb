#
# Cookbook:: chef_wordpress
# Recipe:: wordpress
#
# Descarga WordPress, genera el archivo wp-config.php e instala WP-CLI para
# completar la configuración inicial automáticamente, dejando el primer blog operativo.

cache_path = Chef::Config[:file_cache_path]
doc_root = node['wordpress']['document_root']
web_user = node['wordpress']['apache']['user']
web_group = node['wordpress']['apache']['group']
apache_svc = node['wordpress']['apache']['service']
tarball_path = "#{cache_path}/wordpress-latest.tar.gz"

# Busca o declara el servicio de Apache sin duplicar recursos si esta receta se prueba de forma aislada
find_resource(:service, apache_svc) do
  supports status: true, restart: true, reload: true
  action :nothing
end

# Garantiza que las utilidades tar y curl estén disponibles para descargar y descomprimir
%w(tar curl).each do |util_pkg|
  package util_pkg do
    action :install
  end
end

# Asegura que el directorio raíz de WordPress exista con el propietario correcto
directory doc_root do
  owner web_user
  group web_group
  mode '0755'
  recursive true
  action :create
end

# Descarga el paquete comprimido oficial de WordPress si aún no ha sido instalado
remote_file tarball_path do
  source node['wordpress']['tarball_url']
  mode '0644'
  not_if { ::File.exist?("#{doc_root}/wp-settings.php") }
end

# Descomprime WordPress en el DocumentRoot y ajusta el propietario de los archivos
execute 'extract_wordpress' do
  command "tar -xzf #{tarball_path} -C #{doc_root} --strip-components=1 && chown -R #{web_user}:#{web_group} #{doc_root}"
  creates "#{doc_root}/wp-settings.php"
end

# Genera el archivo wp-config.php a partir de la plantilla ERB
template "#{doc_root}/wp-config.php" do
  source 'wp-config.php.erb'
  owner web_user
  group web_group
  mode '0640'
  sensitive true
  variables(
    db_name: node['wordpress']['db']['name'],
    db_user: node['wordpress']['db']['user'],
    db_password: node['wordpress']['db']['password'],
    db_host: node['wordpress']['db']['host'],
    table_prefix: node['wordpress']['db']['prefix'],
    salts: node['wordpress']['salts']
  )
end

# Descarga WP-CLI para automatizar la instalación inicial del primer blog sin pasos manuales
remote_file '/usr/local/bin/wp' do
  source node['wordpress']['wp_cli_url']
  owner 'root'
  group 'root'
  mode '0755'
  action :create_if_missing
end

# Ejecuta la instalación inicial de WordPress (creación de tablas, usuario admin y primer blog)
execute 'install_wordpress_site' do
  command [
    '/usr/local/bin/wp core install',
    "--path=#{doc_root}",
    "--url='#{node['wordpress']['site']['url']}'",
    "--title='#{node['wordpress']['site']['title']}'",
    "--admin_user='#{node['wordpress']['site']['admin_user']}'",
    "--admin_password='#{node['wordpress']['site']['admin_password']}'",
    "--admin_email='#{node['wordpress']['site']['admin_email']}'",
    '--skip-email',
    '--allow-root',
    "&& chown -R #{web_user}:#{web_group} #{doc_root}",
  ].join(' ')
  sensitive true
  not_if "/usr/local/bin/wp core is-installed --path=#{doc_root} --allow-root"
  notifies :restart, "service[#{apache_svc}]", :delayed
end

# Ajusta el contexto SELinux del DocumentRoot en RHEL/CentOS/AlmaLinux si SELinux está activo
execute 'set_wordpress_selinux_context' do
  command "chcon -R -t httpd_sys_rw_content_t #{doc_root}"
  only_if { platform_family?('rhel', 'fedora') && ::File.exist?('/sys/fs/selinux/enforce') && ::File.read('/sys/fs/selinux/enforce').strip == '1' }
end
