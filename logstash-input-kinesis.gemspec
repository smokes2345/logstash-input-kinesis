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

  spec.add_runtime_dependency "logstash-core-plugin-api", ">= 1.60", "<= 2.99"

  spec.add_development_dependency 'logstash-devutils'
  spec.add_development_dependency 'jar-dependencies', '~> 0.4'
  spec.add_development_dependency "logstash-codec-json"
end