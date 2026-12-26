# -*- mode: ruby -*-
# vi: set ft=ruby :
#
# Vagrantfile para levantar directamente una máquina virtual Ubuntu 22.04
# y aprovisionar el servidor WordPress mediante Chef (Cinc Solo).

Vagrant.configure('2') do |config|
  # Imagen base oficial de Ubuntu 22.04
  config.vm.box = 'bento/ubuntu-22.04'
  config.vm.hostname = 'wordpress-server'

  # Redirección de puertos para acceder al blog desde el navegador en http://localhost:8080
  config.vm.network 'forwarded_port', guest: 80, host: 8080, auto_correct: true

  # Red privada opcional para acceder directamente por IP (http://192.168.33.40)
  config.vm.network 'private_network', ip: '192.168.33.40'

  # Sincroniza este cookbook dentro de una ruta estándar de cookbooks en la VM
  config.vm.synced_folder '.', '/tmp/chef-repo/cookbooks/chef_wordpress'

  # Recursos asignados a la VM en VirtualBox (1.5 GB RAM recomendados para MySQL 8 + Apache + PHP)
  config.vm.provider 'virtualbox' do |vb|
    vb.name = 'chef_wordpress_vm'
    vb.memory = '1536'
    vb.cpus = 2
  end

  # Instala Cinc (compilación libre y compatible de Chef Infra Client) si aún no existe
  config.vm.provision 'shell', name: 'install_cinc', inline: <<-SHELL
    set -e
    if [ ! -x /opt/cinc/bin/cinc-solo ]; then
      apt-get update
      apt-get install -y curl ca-certificates
      curl -L https://omnitruck.cinc.sh/install.sh | bash -s -- -v 18
    fi
  SHELL

  # Ejecuta Chef (Cinc Solo) aplicando la receta principal del cookbook chef_wordpress
  config.vm.provision 'shell', name: 'chef_provision', inline: <<-SHELL
    set -e
    cat <<EOF > /tmp/solo.rb
cookbook_path '/tmp/chef-repo/cookbooks'
file_cache_path '/tmp/chef-cache'
EOF
    /opt/cinc/bin/cinc-solo -c /tmp/solo.rb -o 'recipe[chef_wordpress::default]' --log_level info
  SHELL
end
