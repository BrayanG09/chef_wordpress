# PI-04 (Prueba de Integración): Verificar que el directorio raíz de WordPress
# y el archivo wp-config.php existen en el servidor

wp_root = '/var/www/wordpress'
wp_config = "#{wp_root}/wp-config.php"
wp_owner = os.redhat? ? 'apache' : 'www-data'
wp_group = os.redhat? ? 'apache' : 'www-data'
wp_dir_mode = '0755'
wp_config_mode = '0640'

control 'pi-04-wordpress' do
  impact 1.0
  title 'Verificar directorio raíz de WordPress y wp-config.php'
  desc 'Comprueba que el directorio de instalación de WordPress y el archivo wp-config.php existan y tengan los permisos esperados.'

  # PI-04: Verificar que el directorio raíz de WordPress exista
  describe directory(wp_root) do
    it { should exist }
    it { should be_directory }
    its('owner') { should eq wp_owner }
    its('group') { should eq wp_group }
    its('mode') { should cmp wp_dir_mode }
  end

  # PI-04: Verificar que wp-config.php exista y sea un archivo regular
  describe file(wp_config) do
    it { should exist }
    it { should be_file }
    its('owner') { should eq wp_owner }
	its('group') { should eq wp_group }
    its('mode') { should cmp wp_config_mode }
  end
end