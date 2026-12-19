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
