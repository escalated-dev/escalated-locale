# frozen_string_literal: true

require 'yaml'
require 'json'

root = File.expand_path('..', __dir__)
catalogues = Dir[File.join(root, 'locales', '*.json')]
abort 'No source catalogues found' if catalogues.empty?

errors = []
catalogues.each do |source|
  locale = File.basename(source, '.json')
  expected = JSON.parse(File.read(source, encoding: 'UTF-8'))
  path = File.join(root, 'packages', 'rubygems', 'locales', "#{locale}.yml")
  begin
    actual = YAML.safe_load_file(path)
    errors << "#{locale} differs from its source catalogue" unless actual == { locale => expected }
  rescue Psych::Exception => e
    errors << "#{locale} is invalid YAML (#{e.class})"
  end
end
abort errors.join("\n") unless errors.empty?

puts "Verified #{catalogues.length} Rails locale catalogues."
