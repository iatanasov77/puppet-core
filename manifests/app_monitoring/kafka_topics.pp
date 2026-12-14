class vs_core::app_monitoring::kafka_topics (
    Array $nodes,
    Array $topics,
) {
    $nodes.each |String $node| {
        $topics.each |String $topic| {
            Exec { "Create Kafka Topic ${topic}":
                command => "docker exec ${node} sh -c \"env -u KAFKA_OPTS /usr/bin/kafka-topics --bootstrap-server ${node}:9092 --create --topic ${topic} --replication-factor 1 --partitions 1\"",
            }
        }
    }
}