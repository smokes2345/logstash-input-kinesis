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

  # Pin the jackson trio (databind, annotations, core) in lockstep at the same
  # version: unpinned, these jars arrive transitively at advisory-age versions
  # via amazon-kinesis-client -> software.amazon.glue:schema-registry-serde
  # (mbknor-jackson-jsonschema hard-pins databind; avro rides the jackson-bom),
  # which leaves core and databind on mismatched versions. A requirement here
  # is a depth-1 Maven dependency, so it wins nearest-wins over those
  # transitive edges. Clears GHSA-7hhh-6rmp-j9qf (jackson-core) and
  # GHSA-wv8q-qhhj-9h54, GHSA-cxp5-3px4-pw24, GHSA-jjjh-jjxp-wpff
  # (jackson-databind). Bump all three together — jackson components must
  # share the same version.
  spec.requirements << "jar 'com.fasterxml.jackson.core:jackson-databind', '2.18.11'"
  spec.requirements << "jar 'com.fasterxml.jackson.core:jackson-annotations', '2.18.11'"
  spec.requirements << "jar 'com.fasterxml.jackson.core:jackson-core', '2.18.11'"

  # Pin the remaining vulnerable transitive layer the same way — a direct
  # requirement here is a depth-1 Maven dependency and wins nearest-wins over
  # every transitive edge.
  # - io.netty:* (all ten vendored modules) resolve via
  #   awssdk:netty-nio-client, whose parent POM pins the netty version. Pin
  #   the modules in lockstep to the newest 4.1.x release: a patch-line bump
  #   that stays drop-in compatible with the SDK's 4.1.x client, clearing the
  #   netty-handler CRITICAL (CVE-2026-75595) and the netty-codec,
  #   netty-codec-http, netty-codec-http2 and netty-handler advisories.
  # - org.apache.kafka:kafka-clients resolves via schema-registry-serde's
  #   kafka.version. 3.9.x clears CVE-2026-35554 and three MEDIUMs, and
  #   replaces the unmaintained org.lz4:lz4-java edge with the maintained
  #   at.yawk.lz4 fork (drop-in net.jpountz API) at 1.10.1 — which carries
  #   its own 2026 advisories (CVE-2026-106451 HIGH et al.), so pin the fork
  #   directly at 1.11.4, the first release clearing all six.
  # - org.xerial.snappy:snappy-java resolves via kafka-clients; clears
  #   CVE-2026-108106, CVE-2026-93451 and CVE-2026-116590.
  # - com.google.guava:guava resolves via the KCL / schema-registry stack;
  #   clears CVE-2026-102554.
  # - org.json:json resolves via everit-json-schema; clears CVE-2026-59171.
  # - com.squareup.wire:* (the whole family) resolve via schema-registry-serde
  #   (wire-schema/wire-compiler for proto schema support). Pin the family in
  #   lockstep so its modules stay internally consistent; clears
  #   CVE-2026-45799 and CVE-2026-63126 on wire-runtime(-jvm).
  spec.requirements << "jar 'io.netty:netty-common', '4.1.137.Final'"
  spec.requirements << "jar 'io.netty:netty-buffer', '4.1.137.Final'"
  spec.requirements << "jar 'io.netty:netty-resolver', '4.1.137.Final'"
  spec.requirements << "jar 'io.netty:netty-transport', '4.1.137.Final'"
  spec.requirements << "jar 'io.netty:netty-transport-classes-epoll', '4.1.137.Final'"
  spec.requirements << "jar 'io.netty:netty-transport-native-unix-common', '4.1.137.Final'"
  spec.requirements << "jar 'io.netty:netty-codec', '4.1.137.Final'"
  spec.requirements << "jar 'io.netty:netty-codec-http', '4.1.137.Final'"
  spec.requirements << "jar 'io.netty:netty-codec-http2', '4.1.137.Final'"
  spec.requirements << "jar 'io.netty:netty-handler', '4.1.137.Final'"
  spec.requirements << "jar 'org.apache.kafka:kafka-clients', '3.9.2'"
  spec.requirements << "jar 'at.yawk.lz4:lz4-java', '1.11.4'"
  spec.requirements << "jar 'org.xerial.snappy:snappy-java', '1.1.10.9'"
  spec.requirements << "jar 'com.google.guava:guava', '33.7.2-jre'"
  spec.requirements << "jar 'org.json:json', '20260719'"
  spec.requirements << "jar 'com.squareup.wire:wire-runtime', '6.4.5'"
  spec.requirements << "jar 'com.squareup.wire:wire-runtime-jvm', '6.4.5'"
  spec.requirements << "jar 'com.squareup.wire:wire-schema', '6.4.5'"
  spec.requirements << "jar 'com.squareup.wire:wire-schema-jvm', '6.4.5'"
  spec.requirements << "jar 'com.squareup.wire:wire-compiler', '6.4.5'"
  spec.requirements << "jar 'com.squareup.wire:wire-grpc-client-jvm', '6.4.5'"
  spec.requirements << "jar 'com.squareup.wire:wire-java-generator', '6.4.5'"
  spec.requirements << "jar 'com.squareup.wire:wire-kotlin-generator', '6.4.5'"
  spec.requirements << "jar 'com.squareup.wire:wire-swift-generator', '6.4.5'"

  spec.add_runtime_dependency "logstash-core-plugin-api", ">= 1.60", "<= 2.99"

  spec.add_development_dependency 'logstash-devutils'
  spec.add_development_dependency 'jar-dependencies', '~> 0.4'
  spec.add_development_dependency "logstash-codec-json"
end