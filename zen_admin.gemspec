require_relative "lib/zen_admin/version"

Gem::Specification.new do |spec|
  spec.name        = "zen_admin"
  spec.version     = ZenAdmin::VERSION
  spec.authors     = [ "Nee Kin" ]
  spec.email       = [ "njgzs@126.com" ]
  spec.homepage    = "https://github.com/neekin/zen_admin"
  spec.summary     = "A lightweight, flexible, and automated Rails admin engine."
  spec.description = "ZenAdmin is a Rails engine that provides automatic resource registration, a modern Admin UI based on Bootstrap 5, a built-in RBAC system, and flexible support for custom bulk and member actions."
  spec.license     = "MIT"
  spec.required_ruby_version = ">= 3.1"
  # Uncomment to allow pushing to any host
  # spec.metadata["allowed_push_host"] = "https://rubygems.org"

  # spec.metadata["homepage_uri"] = spec.homepage
  # spec.metadata["source_code_uri"] = spec.homepage
  # spec.metadata["changelog_uri"] = "#{spec.homepage}/blob/main/CHANGELOG.md"

  spec.files = Dir.chdir(File.expand_path(__dir__)) do
    Dir["{app,config,db,lib}/**/*", "MIT-LICENSE", "Rakefile", "README.md"]
  end

  spec.add_dependency "rails", "~> 8.0"
  spec.add_dependency "turbo-rails", "~> 2.0"
  spec.add_dependency "stimulus-rails", "~> 1.3"
  spec.add_dependency "importmap-rails", "~> 2.2"
  spec.add_dependency "kaminari", "~> 1.2"
  spec.add_dependency "pundit", "~> 2.3"
  spec.add_dependency "bcrypt", "~> 3.1"
  spec.add_dependency "ransack", "~> 4.4"
end
