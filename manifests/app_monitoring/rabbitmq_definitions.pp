class vs_core::app_monitoring::rabbitmq_definitions (
    Hash $config = {},
    String $rabbitmqDirectory,
) {
    $exchanges = $config['exchanges'].map |$exchange| {
        {
            "name"          => "${exchange['name']}",
            "vhost"         => "/",
            "type"          => "${exchange['type']}",
            "durable"       => true,
            "auto_delete"   => false,
            "internal"      => false,
            "arguments"     => {}
        }
    }
    
    $queues = $config['queues'].map |$queue| {
        {
            "name"          => "${queue['name']}",
            "vhost"         => "/",
            "durable"       => true,
            "auto_delete"   => false,
            "arguments"     => {}
        }
    }
    
    $bindings = $config['bindings'].map |$binding| {
        {
            "source"            => "${binding['source']}",
            "vhost"             => "/",
            "destination"       => "${binding['destination']}",
            "destination_type"  => "queue",
            "routing_key"       => "${binding['routing_key']}",
            "arguments"         => {}
        }
    }
    
    File { 'rabbitmq_definitions':
        path    => "${rabbitmqDirectory}/configs/definitions.json",
        owner   => root,
        group   => root,
        mode    => '0644',
        content => template( 'vs_core/app_monitoring/rabbitmq/configs/definitions.json.erb' ),
    }
}