class vs_core::app_monitoring::consumers (
    Hash $config                = {},
    String $systemd_unit_path   = '/etc/systemd/system',
    String $hostIp              = '0.0.0.0',
) {
    File { 'monitoring_consumers_bin_dir':
        path    => '/usr/local/bin/monitoring_consumers',
        ensure  => directory,
        mode    => '0777',
    }
    
    $config.each |String $consumerKey, Hash $consumer| {
        File { "consumer_bin_${consumerKey}":
            ensure  => file,
            path    => "/usr/local/bin/monitoring_consumers/${consumerKey}",
            content => template( 'vs_core/app_monitoring/consumer.command.erb' ),
            mode    => '0777',
            require => File['monitoring_consumers_bin_dir'],
        }
        
        File { "${consumerKey}.service":
            ensure  => file,
            path    => "${systemd_unit_path}/consumer_${consumerKey}.service",
            content => template( 'vs_core/app_monitoring/consumer.service.erb' ),
            mode    => '0644',
            require => File["consumer_bin_${consumerKey}"],
            notify  => [
                Exec['daemon-reload'],
                Service["consumer_${consumerKey}"],
            ],
        }
        
        Service { "consumer_${consumerKey}":
            ensure      => 'running',
            enable      => true,
            provider    => systemd,
            timeout     => 3600,
            require     => File["${consumerKey}.service"],
        }
    }
}