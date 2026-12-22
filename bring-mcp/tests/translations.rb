require 'yaml'

app = File.expand_path('..', __dir__)
fields = YAML.safe_load(File.read("#{app}/config.yaml")).fetch('schema').keys.sort
%w[de en].each do |language|
  entries = YAML.safe_load(File.read("#{app}/translations/#{language}.yaml")).fetch('configuration')
  abort "Unexpected fields in #{language}" unless entries.keys.sort == fields
  entries.each do |field, entry|
    %w[name description].each do |key|
      value = entry.fetch(key)
      abort "Invalid #{language}.#{field}.#{key}" unless value.is_a?(String) && !value.strip.empty?
    end
  end
end

# Home Assistant hides optional keys that are absent from options.
config = YAML.safe_load(File.read("#{app}/config.yaml"))
{'openai_tunnel_id' => 'str?', 'openai_api_key' => 'password?'}.each do |key, type|
  abort "Expected blank default for #{key}" unless config.fetch('options').fetch(key) == ''
  abort "Invalid optional field #{key}" unless config.fetch('schema').fetch(key) == type
end
