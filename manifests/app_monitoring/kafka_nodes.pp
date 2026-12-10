class vs_core::app_monitoring::kafka_nodes (
    String $kafkaDirectory,
    Array $nodes,
) {
    $nodes.each |String $node| {
        File { "kafka_node_${node}":
            path    => "${kafkaDirectory}/${node}",
            ensure  => directory,
            mode    => '0755',
        }
        
        File { "kafka_node_${node}_data":
            path    => "${kafkaDirectory}/${node}/data",
            ensure  => directory,
            mode    => '0777',
            require => File["kafka_node_${node}"],
        }
        
        Exec { "Change owner and group to user.group on ${node}_data":
            command => "/bin/chown -R 1000:1000 ${kafkaDirectory}/${node}/data",
            require => File["kafka_node_${node}_data"],
        }
    }
}