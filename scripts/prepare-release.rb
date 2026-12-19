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
  lines = File.readlines(path).map do |line|
    if line.start_with?('[![App version ', '| [Bring MCP](bring-mcp/README.md)', '# Bring MCP ')
      line.gsub(current, version)
    else
      line
    end
  end
  File.write(path, lines.join)
end
