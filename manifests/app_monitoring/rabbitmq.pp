/**
 * Manual: https://medium.com/@ademola_emmanuel/rabbitmq-as-code-how-to-manage-exchanges-queues-and-users-with-definitions-json-b497bf0749b0
 */
class vs_core::app_monitoring::rabbitmq (
    Hash $config                = {},
    String $systemd_unit_path   = '/etc/systemd/system',
    String $hostIp              = '0.0.0.0',
) {
    $rabbitmqDirectory = '/opt/rabbitmq'
    
    File { 'rabbitmq_opt_dir':
        path    => "${rabbitmqDirectory}",
        ensure  => directory,
        mode    => '0755',
    }
    
    File { 'rabbitmq_configs_dir':
        path    => "${rabbitmqDirectory}/configs",
        ensure  => directory,
        mode    => '0755',
        require => File['rabbitmq_opt_dir'],
    }
    
    File { 'rabbitmq_config':
        path    => "${rabbitmqDirectory}/configs/rabbitmq.conf",
        owner   => root,
        group   => root,
        mode    => '0644',
        content => template( 'vs_core/app_monitoring/rabbitmq/configs/rabbitmq.conf.erb' ),
        require => File['rabbitmq_configs_dir'],
    }
    
    File { 'rabbitmqadmin_config':
        path    => "${rabbitmqDirectory}/configs/rabbitmqadmin.conf",
        owner   => root,
        group   => root,
        mode    => '0644',
        content => template( 'vs_core/app_monitoring/rabbitmq/configs/rabbitmqadmin.conf.erb' ),
        require => File['rabbitmq_configs_dir'],
    }
    
    File { 'rabbitmq_enabled_plugins':
        path    => "${rabbitmqDirectory}/configs/enabled_plugins",
        owner   => root,
        group   => root,
        mode    => '0644',
        content => template( 'vs_core/app_monitoring/rabbitmq/configs/enabled_plugins.erb' ),
        require => File['rabbitmq_configs_dir'],
    }
    
    File { 'rabbitmq_docker_compose_file':
        path    => "${rabbitmqDirectory}/docker-compose.yml",
        owner   => root,
        group   => root,
        mode    => '0644',
        content => template( 'vs_core/app_monitoring/rabbitmq/docker-compose.yml.erb' ),
        require => File['rabbitmq_opt_dir'],
    }
    
    class { 'vs_core::app_monitoring::rabbitmq_definitions':
        config              => $config,
        rabbitmqDirectory   => $rabbitmqDirectory,
        require             => File['rabbitmq_configs_dir'],
    }
    
    docker_compose { 'rabbitmq_docker_compose':
        ensure          => present,
        
        compose_files   => ["${rabbitmqDirectory}/docker-compose.yml"],
        #up_args         => '-it',
        
        require         => [
            File['rabbitmq_docker_compose_file'],
            File['rabbitmq_config'],
            File['rabbitmq_definitions'],
            File['rabbitmq_enabled_plugins'],
            Class['vs_core::app_monitoring::rabbitmq_definitions'],
        ],
    }
    
    File { 'rabbitmq.service':
        path    => "${systemd_unit_path}/rabbitmq.service",
        owner   => root,
        group   => root,
        mode    => '0644',
        content => template( 'vs_core/app_monitoring/rabbitmq/docker_compose.service.erb' ),
        notify  => [
            Exec['daemon-reload'],
            Service['rabbitmq'],
        ],
    }
    
    service { 'rabbitmq':
        ensure      => running,
        enable      => true,
        provider    => systemd,
        timeout     => 3600,
        require     => File['rabbitmq.service'],
    }
}