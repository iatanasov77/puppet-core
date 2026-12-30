class vs_core::app_monitoring::grafana_config (
    Hash $config,
    String $grafanaDirectory,
) {
    File { 'monitoring_grafana_datasources_configs':
        path    => "${grafanaDirectory}/configs",
        ensure  => directory,
        mode    => '0755',
    }
    
    File { 'monitoring_grafana_datasources_rules':
        path    => "${grafanaDirectory}/rules",
        ensure  => directory,
        mode    => '0755',
    }
    
    if ( $config['dataSources']['prometheus']['enabled'] ) {
        $prometheusConfig = $config['dataSources']['prometheus']
        
        File { 'grafana_prometheus_config':
            path    => "${grafanaDirectory}/configs/prometheus.yml",
            owner   => root,
            group   => root,
            mode    => '0644',
            content => template( 'vs_core/app_monitoring/grafana/configs/prometheus.yml.erb' ),
            require => File['monitoring_grafana_datasources_configs'],
        }
        
        File { 'grafana_prometheus_alertmanager_config':
            path    => "${grafanaDirectory}/configs/alertmanager.yml",
            owner   => root,
            group   => root,
            mode    => '0644',
            content => template( 'vs_core/app_monitoring/grafana/configs/alertmanager.yml.erb' ),
            require => File['monitoring_grafana_datasources_configs'],
        }
        
        #######################################
        # Alert Rules
        #######################################
        File { 'alert-rules-blackbox-exporter':
            path    => "${grafanaDirectory}/rules/alerts.yml",
            owner   => root,
            group   => root,
            mode    => '0644',
            content => template( 'vs_core/app_monitoring/grafana/rules/alerts.yml.erb' ),
            require => File['monitoring_grafana_datasources_rules'],
        }
        
        #######################################
        # Email Templates
        #######################################
        File { 'alertmanager-email':
            ensure  => present,
            path    => "${grafanaDirectory}/configs/alertmanager-email.tmpl",
            owner   => 'root',
            group   => 'root',
            mode    => '0777',
            source  => 'puppet:///modules/vs_core/alertmanager-email.tmpl',
            require => File['monitoring_grafana_datasources_configs'],
        }
        
        File { 'app_monitoring_grafana_datasource_prometheus_exporter_blackbox':
            path    => "${grafanaDirectory}/configs/blackbox.yml",
            owner   => root,
            group   => root,
            mode    => '0644',
            content => template( 'vs_core/app_monitoring/grafana/configs/blackbox.yml.erb' ),
            require => File['monitoring_grafana_datasources_configs'],
        }
    }
    
    ####################################################
    # Datasources
    ####################################################
    File { 'monitoring_grafana_datasources':
        path    => "${grafanaDirectory}/datasources",
        ensure  => directory,
        mode    => '0755',
    }
    
    if ( $config['dataSources']['golioth_websocket_gameplatform_games']['enabled'] ) {
        $goliothWebsocketGameplatformGamesConfig = $config['dataSources']['golioth_websocket_gameplatform_games']
        File { 'app_monitoring_grafana_datasource_golioth_websocket_gameplatform_games':
            path    => "${grafanaDirectory}/datasources/golioth_websocket_gameplatform_games.yaml",
            owner   => root,
            group   => root,
            mode    => '0644',
            content => template( 'vs_core/app_monitoring/grafana/datasources/golioth-websocket.yaml.erb' ),
            require => File['monitoring_grafana_datasources'],
        }
    }
    
    if ( $config['dataSources']['prometheus']['enabled'] ) {
        File { 'app_monitoring_grafana_datasource_prometheus':
            path    => "${grafanaDirectory}/datasources/prometheus.yaml",
            owner   => root,
            group   => root,
            mode    => '0644',
            content => template( 'vs_core/app_monitoring/grafana/datasources/prometheus.yaml.erb' ),
            require => File['monitoring_grafana_datasources'],
        }
    }
    
    if ( $config['dataSources']['graphite']['enabled'] ) {
        $graphiteConfig = $config['dataSources']['graphite']
        
        File { 'monitoring_grafana_datasource_graphite':
            path    => "${grafanaDirectory}/datasources/graphite.yaml",
            owner   => root,
            group   => root,
            mode    => '0644',
            content => template( 'vs_core/app_monitoring/grafana/datasources/graphite.yaml.erb' ),
            require => File['monitoring_grafana_datasources'],
        }
    }
    
    ####################################################
    # Dashboards
    ####################################################
    File { 'monitoring_grafana_dashboards':
        path    => "${grafanaDirectory}/dashboards",
        ensure  => directory,
        mode    => '0755',
    }
    
    if ( $config['dataSources']['prometheus']['enabled'] ) {
        $config['dashboards'].each |String $dashboard| {
            wget::fetch { "monitoring_grafana_dashboard_${dashboard}":
                source      => "http://downloads.vankosoft.org/dashboards/0-${dashboard}.json",
                destination => "${grafanaDirectory}/dashboards/${dashboard}.json",
                verbose     => true,
                mode        => '0644',
                cache_dir   => '/var/cache/wget',
                require => File['monitoring_grafana_dashboards'],
            }
        }
        
        #######################################
        # SSL Certificates
        #######################################
        class { 'vs_core::app_monitoring::prometheus_ssl_certificates':
            grafanaDirectory    => $grafanaDirectory,
            sslCertificates     => $config['dataSources']['prometheus']['sslCertificates'],
            # notify              => Service['grafana'],
            stage               => 'after-main',
        }
    }
}