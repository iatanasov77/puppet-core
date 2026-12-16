class vs_core::app_monitoring (
    Hash $grafanaConfig,
    Hash $kafkaConfig,
    Hash $rabbitmqConfig,
    
    String $systemd_unit_path   = '/etc/systemd/system',
    String $hostIp              = '0.0.0.0',
) {
    if $grafanaConfig['enabled'] {
        class { 'vs_core::app_monitoring::grafana':
            config => $grafanaConfig,
        }
    }
    
    if $kafkaConfig['enabled'] {
        class { 'vs_core::app_monitoring::kafka':
            config  => $kafkaConfig,
        }
    }
    
    if $rabbitmqConfig['enabled'] {
        class { 'vs_core::app_monitoring::rabbitmq':
            config => $rabbitmqConfig,
        }
    }
    
    File { 'monitoring.sh':
        path    => "/usr/local/bin/monitoring.sh",
        owner   => root,
        group   => root,
        mode    => '0777',
        content => template( 'vs_core/app_monitoring/monitoring.sh.erb' ),
    }
}