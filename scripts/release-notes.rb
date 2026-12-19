version = ARGV.fetch(0)
sections = File.read('bring-mcp/CHANGELOG.md').split(/^## /).select do |section|
  section.lines.first.to_s.strip == version
end
abort "Expected one changelog entry for #{version}" unless sections.size == 1
body = sections.first.lines.drop(1).join.strip
abort "Missing release notes for #{version}" unless body.match?(/^- [[:alnum:]]/)
puts body
