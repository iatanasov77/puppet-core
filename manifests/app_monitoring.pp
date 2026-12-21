class vs_core::app_monitoring (
    Hash $grafanaConfig,
    Hash $kafkaConfig,
    Hash $rabbitmqConfig,
    Hash $consumersConfig,
    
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
    
    class { 'vs_core::app_monitoring::consumers':
        config => $consumersConfig,
    }
}