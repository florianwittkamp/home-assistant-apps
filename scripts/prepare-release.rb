require 'rubygems/version'

version = ARGV.fetch(0)
abort 'Expected X.Y.Z' unless /\A(0|[1-9]\d*)\.(0|[1-9]\d*)\.(0|[1-9]\d*)\z/.match?(version)
config = 'bring-mcp/config.yaml'
source = File.read(config)
current = source[/^version: "([^"]+)"$/, 1]
abort 'Release must increase the app version' unless Gem::Version.new(version) > Gem::Version.new(current)
image = 'ghcr.io/florianwittkamp/ha-bring-mcp'
source = source.sub(/^version: .+$/, "version: \"#{version}\"")
source << "image: #{image}\n" unless source.match?(/^image:/)
abort 'Unexpected registry' unless source.lines.include?("image: #{image}\n")
File.write(config, source)
%w[README.md bring-mcp/README.md bring-mcp/DOCS.md].each do |path|
  File.write(path, File.read(path).gsub(current, version))
end
