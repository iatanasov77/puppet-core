class vs_core::app_monitoring::grafana_create_dashboards (
    String $grafanaHost,
    Array $dashboards,
) {
    /*  
    class { 'vs_core::app_monitoring::grafana_service_token':
        grafanaHost => "${grafanaHost}",
    }
    $serviceToken = loadjson( '/tmp/GrafanaServiceToken.json' )
    */
    $serviceToken = ''
    
    # Debugging
    #============
    # fail( "Count Dashboards Passed: ${dashboards.length}" )
    
    File { 'grafana_debug_dir':
        path    => "/opt/grafana/debug",
        ensure  => directory,
        mode    => '0777',
    }
    
    $dashboards.each |String $dashboard| {
        # Debugging
        #============
        # fail( "Dashboard Name: ${dashboard}" )
        
        vs_core::app_monitoring::grafana_dashboard { "Grafana Dashboard ${dashboard}":
            grafanaHost     => $grafanaHost,
            serviceToken    => $serviceToken,
            dashboard       => $dashboard,
            require         => [
                # Class['vs_core::app_monitoring::grafana_service_token'],
                File['grafana_debug_dir']
            ],
        }
    }
}