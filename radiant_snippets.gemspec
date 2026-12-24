require_relative "lib/radiant_snippets/version"

Gem::Specification.new do |spec|
  spec.name        = "radiant_snippets"
  spec.version     = RadiantSnippets::VERSION
  spec.authors     = [ "Jim Gay", "Dean Satchell" ]
  spec.homepage    = "https://github.com/dsatch/radiant-snippets-extension"
  spec.summary     = "Snippets for Radiant CMS."
  spec.description = "Reusable bits of content for Radiant pages and layouts, on Rails 8."
  spec.license     = "MIT"

  spec.required_ruby_version = ">= 3.3"

  spec.metadata["homepage_uri"]    = spec.homepage
  spec.metadata["source_code_uri"] = spec.homepage

  spec.add_dependency "radiant"

  spec.files = Dir.chdir(File.expand_path(__dir__)) do
    Dir["{app,config,db}/**/*", "lib/**/*", "LICENSE", "README.md"]
  end
end
