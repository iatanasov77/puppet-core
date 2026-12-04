class vs_core::app_monitoring::prometheus_ssl_certificates (
    String $grafanaDirectory,
    Array $sslCertificates,
) {
    File { 'monitoring_grafana_datasources_certs':
        path    => "${grafanaDirectory}/certs",
        ensure  => directory,
        mode    => '0755',
    }
    
    $sslCertificates.each |String $sslCertificate| {
        Exec { "Copy TLS Cert ${sslCertificate}":
            command => "/usr/bin/cp /etc/pki/tls/certs/${sslCertificate}.crt ${grafanaDirectory}/certs/${sslCertificate}.crt",
            require => File['monitoring_grafana_datasources_certs'],
        }
        Exec { "Copy TLS Key ${sslCertificate}":
            command => "/usr/bin/cp /etc/pki/tls/private/${sslCertificate}.key ${grafanaDirectory}/certs/${sslCertificate}.key",
            require => File['monitoring_grafana_datasources_certs'],
        }
    }
}