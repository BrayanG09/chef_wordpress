# PI-03 (Prueba de Integración): Verificar que MySQL esté instalado y activo,
# escuche en el puerto 3306 y tenga la base de datos creada

db_name = 'wordpress_db'

control 'pi-03-mysql' do
  impact 1.0
  title 'Verificar instalación, servicio, puerto y base de datos de MySQL'
  desc 'Comprueba que MySQL esté instalado y en ejecución, escuche en el puerto 3306 y contenga la base de datos configurada.'

  # PI-03: Verificar que el paquete servidor de MySQL esté instalado según la plataforma
  describe package('mysql-server') do
    it { should be_installed }
  end

  # PI-03: Verificar que el servicio de MySQL esté habilitado y activo
  if os.debian?
    describe service('mysql') do
      it { should be_installed }
      it { should be_enabled }
      it { should be_running }
    end
  elsif os.redhat?
    describe service('mysqld') do
      it { should be_installed }
      it { should be_enabled }
      it { should be_running }
    end
  end

  # PI-03: Verificar que MySQL escuche en el puerto 3306
  describe port(3306) do
    it { should be_listening }
  end

  # PI-03: Verificar que la base de datos exista en MySQL
  describe command("mysql -N -B -e \"SELECT SCHEMA_NAME FROM INFORMATION_SCHEMA.SCHEMATA WHERE SCHEMA_NAME = '#{db_name}';\"") do
    its('exit_status') { should eq 0 }
    its('stdout') { should match(/^#{Regexp.escape(db_name)}$/) }
  end
end