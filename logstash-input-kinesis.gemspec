# coding: utf-8
version = File.read(File.expand_path(File.join(File.dirname(__FILE__), "VERSION"))).strip

Gem::Specification.new do |spec|
  spec.name          = "logstash-input-kinesis"
  spec.version       = version
  spec.authors       = ["Brian Palmer"]
  spec.email         = ["brian@codekitchen.net"]
  spec.summary       = "Receives events through an AWS Kinesis stream"
  spec.description   = %q{This gem is a logstash plugin required to be installed on top of the Logstash core pipeline using $LS_HOME/bin/plugin install gemname. This gem is not a stand-alone program}
  spec.homepage      = "https://github.com/logstash-plugins/logstash-input-kinesis"
  spec.licenses      = ['Apache-2.0']

  spec.files         = Dir['lib/**/*','spec/**/*','vendor/**/*','*.gemspec','*.md','CONTRIBUTORS','Gemfile','LICENSE','NOTICE.TXT','VERSION']
  spec.test_files    = spec.files.grep(%r{^(test|spec|features)/})
  spec.require_paths = ['lib', 'vendor/jar-dependencies/runtime-jars']

  # Special flag to let us know this is actually a logstash plugin
  spec.metadata      = { "logstash_plugin" => "true", "logstash_group" => "input" }

  spec.platform      = 'java'

  spec.add_runtime_dependency 'logstash-core', '>= 8.9.0'

  spec.requirements << "jar 'software.amazon.kinesis:amazon-kinesis-client', '2.7.3'"
  spec.requirements << "jar 'software.amazon.awssdk:sts', '2.33.0'"

  # Direct pins for artifacts that are otherwise pulled transitively at
  # advisory-age versions. Declaring them here keeps the vendored jar graph
  # deterministic (jar-dependencies/Maven nearest-wins at depth 1) instead of
  # inheriting whatever a transitive dependency happens to request.
  # jackson-databind 2.10.1 (via mbknor-jackson-jsonschema 1.0.39) -> 2.14.3:
  #   CVE-2020-25649, CVE-2020-36518, CVE-2021-46877, CVE-2022-42003, CVE-2022-42004
  #   (minimum patched is 2.13.4.2; 2.14.3 is the closest release that also
  #   lines up databind/annotations with the jackson-core 2.14.3 already in the graph)
  spec.requirements << "jar 'com.fasterxml.jackson.core:jackson-databind', '2.14.3'"
  spec.requirements << "jar 'com.fasterxml.jackson.core:jackson-annotations', '2.14.3'"
  spec.requirements << "jar 'com.fasterxml.jackson.core:jackson-core', '2.14.3'"
  # netty 4.1.124.Final (via awssdk netty-nio-client 2.33.0) -> 4.1.136.Final:
  #   CVE-2025-67735 (>= 4.1.129), CVE-2026-45416 (>= 4.1.135), CVE-2026-56819 (>= 4.1.136).
  #   Pin the whole netty module set so the graph never mixes 4.1.124 and 4.1.136 jars.
  %w[netty-buffer netty-codec netty-codec-http netty-codec-http2 netty-common
     netty-handler netty-resolver netty-transport netty-transport-classes-epoll
     netty-transport-native-unix-common].each do |artifact|
    spec.requirements << "jar 'io.netty:#{artifact}', '4.1.136.Final'"
  end
  # kafka-clients 3.6.1 (via schema-registry-serde 1.1.24) -> 3.9.1:
  #   CVE-2024-31141 (fixed >= 3.8.0), CVE-2024-56128 (3.8.0 is itself in the
  #   affected set; fixed 3.7.2/3.8.1), CVE-2025-27818 (OSV CPE range 2.3.0 ->
  #   fixed 3.9.1). 3.9.1 is the lowest release clearing all three rows.
  spec.requirements << "jar 'org.apache.kafka:kafka-clients', '3.9.1'"

  spec.add_runtime_dependency "logstash-core-plugin-api", ">= 1.60", "<= 2.99"

  spec.add_development_dependency 'logstash-devutils'
  spec.add_development_dependency 'jar-dependencies', '~> 0.4'
  spec.add_development_dependency "logstash-codec-json"
end