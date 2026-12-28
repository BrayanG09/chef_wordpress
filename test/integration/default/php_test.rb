# PI-02 (Prueba de Integración): Verificar que PHP está instalado
# y que el comando ´php -v´ se ejecuta correctamente

control 'pi-02-php' do
    impact 1.0
    title 'Verificar instalación y funcionamiento de PHP'
    desc 'Comprueba que PHP y su respectivo conector con MySQL estén instalados y que el comando php -v se ejecute sin errores.'

    # PI-02 (Prueba de Integración): Verificar que el paquete base de PHP esté instalado
    describe package('php') do
        it { should be_installed }
    end

    # PI-02 (Prueba de Integración): Verificar que el conector de PHP con MySQL esté instalado según la plataforma
    if os.debian?
        describe package('php-mysql') do
            it { should be_installed }
        end
    elsif os.redhat?
        describe package('php-mysqlnd') do
            it { should be_installed }
        end
    end

    # PI-02 (Prueba de Integración): Verificar que el comando ´php -v´ se ejecute correctamente
    describe command('php -v') do
        its('exit_status') { should eq 0 }
        its('stdout') { should match(/PHP \d+\.\d+/) }
    end
end