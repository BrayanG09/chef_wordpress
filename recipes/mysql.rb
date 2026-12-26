#
# Cookbook:: chef_wordpress
# Recipe:: mysql
#
# Instala el servidor de base de datos MySQL, inicia el servicio y crea
# de forma idempotente la base de datos y el usuario dedicados para WordPress.

mysql_pkg = node['wordpress']['mysql']['package']
mysql_svc = node['wordpress']['mysql']['service']
sql_init_file = "#{Chef::Config[:file_cache_path]}/wordpress_db_init.sql"

# Instala el paquete de MySQL Server
package mysql_pkg do
  action :install
end

# Habilita en el arranque e inicia el servicio de MySQL
service mysql_svc do
  supports status: true, restart: true, reload: true
  action [:enable, :start]
end

# Genera el script SQL de inicialización de base de datos y usuario
template sql_init_file do
  source 'wordpress_db_init.sql.erb'
  owner 'root'
  group 'root'
  mode '0600'
  sensitive true
  variables(
    db_name: node['wordpress']['db']['name'],
    db_user: node['wordpress']['db']['user'],
    db_password: node['wordpress']['db']['password'],
    db_host: node['wordpress']['db']['host']
  )
  notifies :run, 'execute[initialize_wordpress_database]', :immediately
end

# Ejecuta el script SQL para crear la base de datos y otorgar privilegios al usuario
execute 'initialize_wordpress_database' do
  command "mysql < #{sql_init_file}"
  sensitive true
  action :nothing
end
