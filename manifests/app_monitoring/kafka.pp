/**
 * Manual: https://medium.com/@darshak.kachchhi/setting-up-a-kafka-cluster-using-docker-compose-a-step-by-step-guide-a1ee5972b122
 */
class vs_core::app_monitoring::kafka (
    Hash $config                = {},
    String $systemd_unit_path   = '/etc/systemd/system',
    String $hostIp              = '0.0.0.0',
) {
    $kafkaDirectory = '/opt/kafka'
    
    File { 'kafka_opt_dir':
        path    => "${kafkaDirectory}",
        ensure  => directory,
        mode    => '0755',
    }
    
    class { 'vs_core::app_monitoring::kafka_nodes':
        kafkaDirectory  => $kafkaDirectory,
        nodes           => $config['nodes'],
        require         => File['kafka_opt_dir'],
    }
    
    File { 'kafka_docker_compose_file':
        path    => "${kafkaDirectory}/docker-compose.yml",
        owner   => root,
        group   => root,
        mode    => '0644',
        content => template( 'vs_core/app_monitoring/kafka/docker-compose.yml.erb' ),
        require => Class['vs_core::app_monitoring::kafka_nodes'],
    }
    
    docker_compose { 'kafka_docker_compose':
        ensure          => present,
        
        compose_files   => ["${kafkaDirectory}/docker-compose.yml"],
        #up_args         => '-it',
        
        require         => [
            File['kafka_docker_compose_file'],
            Class['vs_core::app_monitoring::kafka_prometheus_exporters'],
        ],
    }
    
    File { 'kafka.service':
        path    => "${systemd_unit_path}/kafka.service",
        owner   => root,
        group   => root,
        mode    => '0644',
        content => template( 'vs_core/app_monitoring/kafka/docker_compose.service.erb' ),
        notify  => [
            Exec['daemon-reload'],
            Service['kafka'],
        ],
    }
    
    service { 'kafka':
        ensure      => running,
        enable      => true,
        provider    => systemd,
        timeout     => 3600,
        require     => File['kafka.service'],
    }
    
    class { 'vs_core::app_monitoring::kafka_prometheus_exporters':
        kafkaDirectory  => $kafkaDirectory,
        nodes           => $config['nodes'],
        exporters       => $config['exporters'],
        require         => [
            Service['kafka']
        ],
    }
    
    class { 'vs_core::app_monitoring::kafka_topics':
        nodes   => $config['nodes'],
        topics  => $config['topics'],
        stage   => 'after-main',
    }
}