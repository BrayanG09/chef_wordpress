#
# Cookbook:: chef_wordpress
# Attributes:: default
#
# Atributos por defecto del cookbook de WordPress.
# Utiliza helpers multiplataforma de Chef (value_for_platform_family) para
# soportar sistemas basados en Ubuntu (Debian) y CentOS/AlmaLinux (RHEL).

# --- Configuración de Apache ---
default['wordpress']['apache']['package'] = value_for_platform_family(
  'debian' => 'apache2',
  %w(rhel fedora) => 'httpd',
  'default' => 'apache2'
)

default['wordpress']['apache']['service'] = value_for_platform_family(
  'debian' => 'apache2',
  %w(rhel fedora) => 'httpd',
  'default' => 'apache2'
)

default['wordpress']['apache']['user'] = value_for_platform_family(
  'debian' => 'www-data',
  %w(rhel fedora) => 'apache',
  'default' => 'www-data'
)

default['wordpress']['apache']['group'] = value_for_platform_family(
  'debian' => 'www-data',
  %w(rhel fedora) => 'apache',
  'default' => 'www-data'
)

default['wordpress']['apache']['vhost_dir'] = value_for_platform_family(
  'debian' => '/etc/apache2/sites-available',
  %w(rhel fedora) => '/etc/httpd/conf.d',
  'default' => '/etc/apache2/sites-available'
)

default['wordpress']['apache']['log_dir'] = value_for_platform_family(
  'debian' => '/var/log/apache2',
  %w(rhel fedora) => '/var/log/httpd',
  'default' => '/var/log/apache2'
)

# --- Configuración de PHP ---
# Paquetes de PHP y extensiones necesarias para WordPress según la familia del SO
default['wordpress']['php']['packages'] = value_for_platform_family(
  'debian' => %w(
    php
    libapache2-mod-php
    php-mysql
    php-curl
    php-gd
    php-mbstring
    php-xml
    php-zip
    php-intl
  ),
  %w(rhel fedora) => %w(
    php
    php-cli
    php-common
    php-fpm
    php-mysqlnd
    php-gd
    php-xml
    php-mbstring
    php-opcache
    php-intl
  ),
  'default' => %w(php php-mysql)
)

# --- Configuración de MySQL ---
default['wordpress']['mysql']['package'] = 'mysql-server'

default['wordpress']['mysql']['service'] = value_for_platform_family(
  'debian' => 'mysql',
  %w(rhel fedora) => 'mysqld',
  'default' => 'mysql'
)

# Parámetros de la base de datos de WordPress
default['wordpress']['db']['name'] = 'wordpress_db'
default['wordpress']['db']['user'] = 'wp_user'
default['wordpress']['db']['password'] = 'WpSecurePass2026!'
default['wordpress']['db']['host'] = 'localhost'
default['wordpress']['db']['prefix'] = 'wp_'

# --- Configuración de WordPress ---
default['wordpress']['document_root'] = '/var/www/wordpress'
default['wordpress']['tarball_url'] = 'https://wordpress.org/latest.tar.gz'
default['wordpress']['wp_cli_url'] = 'https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar'

# Datos de configuración inicial del sitio para que el primer blog quede operativo al terminar
default['wordpress']['site']['url'] = 'http://localhost:8080'
default['wordpress']['site']['title'] = 'Blog WordPress - Grupo 9'
default['wordpress']['site']['admin_user'] = 'admin'
default['wordpress']['site']['admin_password'] = 'AdminWp2026!'
default['wordpress']['site']['admin_email'] = 'admin@example.com'

# Claves y salts de seguridad para wp-config.php (valores deterministas para mantener idempotencia)
default['wordpress']['salts'] = {
  'AUTH_KEY' => 'g9-unir-auth-key-2026-wordpress-chef-automation-01',
  'SECURE_AUTH_KEY' => 'g9-unir-secure-auth-key-2026-wordpress-chef-02',
  'LOGGED_IN_KEY' => 'g9-unir-logged-in-key-2026-wordpress-chef-03',
  'NONCE_KEY' => 'g9-unir-nonce-key-2026-wordpress-chef-04',
  'AUTH_SALT' => 'g9-unir-auth-salt-2026-wordpress-chef-05',
  'SECURE_AUTH_SALT' => 'g9-unir-secure-auth-salt-2026-wordpress-chef-06',
  'LOGGED_IN_SALT' => 'g9-unir-logged-in-salt-2026-wordpress-chef-07',
  'NONCE_SALT' => 'g9-unir-nonce-salt-2026-wordpress-chef-08',
}
