class vs_core::app_monitoring::kafka_prometheus_exporters (
    String $kafkaDirectory,
    Array $nodes,
    Hash $exporters,
) {
    File { 'kafka_prometheus_dir':
        path    => "${kafkaDirectory}/prometheus",
        ensure  => directory,
        mode    => '0777',
    }
    
    Exec { "Change owner and group to user.group on Prometheus Exporters Directory":
        command => "/bin/chown -R 1000:1000 ${kafkaDirectory}/prometheus",
        require => File['kafka_prometheus_dir'],
    }
    
    $exporters.each |String $exporter, Hash $exporterConfig| {
        
        if ( $exporter == 'JmxExporter' ) {
            File { 'kafka_prometheus_jmx_dir':
                path    => "${kafkaDirectory}/prometheus/jmxagent",
                ensure  => directory,
                mode    => '0777',
                require => File['kafka_prometheus_dir'],
            }
            
            ############################################################################################
            # There are many ways to Install JMX Exporter
            ############################################################################################
            wget::fetch { "Install JMX Exporter":
                source      => "https://repo1.maven.org/maven2/io/prometheus/jmx/jmx_prometheus_javaagent/${exporterConfig['version']}/jmx_prometheus_javaagent-${exporterConfig['version']}.jar",
                destination => "${kafkaDirectory}/prometheus/jmxagent/jmx_prometheus_javaagent.jar",
                verbose     => true,
                mode        => '0777',
                cache_dir   => '/var/cache/wget',
                require     => File['kafka_prometheus_jmx_dir'],
            }
            
            wget::fetch { "Install JMX Exporter Config":
                source      => "https://raw.githubusercontent.com/prometheus/jmx_exporter/refs/heads/main/examples/${exporterConfig['config']}",
                destination => "${kafkaDirectory}/prometheus/jmxagent/kafka-config.yml",
                verbose     => true,
                mode        => '0777',
                cache_dir   => '/var/cache/wget',
                require     => File['kafka_prometheus_jmx_dir'],
            }
        }
        
    }
}