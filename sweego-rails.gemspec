# frozen_string_literal: true

require_relative "lib/sweego_rails/version"

Gem::Specification.new do |spec|
  spec.name = "sweego-rails"
  spec.version = SweegoRails::VERSION
  spec.authors = ["Level UP Solutions"]
  spec.summary = "Sends Action Mailer emails through the Sweego API and verifies Sweego's webhooks"
  spec.description = "Adds a :sweego delivery method to Action Mailer, which sends through the Sweego API " \
                     "(https://www.sweego.io) instead of SMTP, with campaign tags, templates and dry runs, " \
                     "and a controller concern that verifies Sweego's signed webhooks."
  spec.homepage = "https://github.com/levups/sweego-rails"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.3"
  spec.metadata["source_code_uri"] = spec.homepage
  spec.metadata["changelog_uri"] = "#{spec.homepage}/blob/main/CHANGELOG.md"
  spec.metadata["documentation_uri"] = "https://levups.github.io/sweego-rails/"
  spec.metadata["bug_tracker_uri"] = "#{spec.homepage}/issues"
  spec.metadata["rubygems_mfa_required"] = "true"
  spec.files = Dir["lib/**/*.rb", "LICENSE", "README.md", "CHANGELOG.md"]
  spec.require_paths = ["lib"]

  spec.add_dependency "actionmailer", ">= 8.0"
  spec.add_dependency "actionpack", ">= 8.0"
  spec.add_dependency "railties", ">= 8.0"
  spec.add_dependency "sweego", "~> 0.1.0"
end
