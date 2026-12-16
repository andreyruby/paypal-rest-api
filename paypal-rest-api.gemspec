# frozen_string_literal: true

require_relative "lib/paypal-api/version"

Gem::Specification.new do |spec|
  spec.name = "paypal-rest-api"
  spec.version = PaypalAPI::VERSION
  spec.authors = ["Andrey Glushkov"]
  spec.email = ["andreyruby@yandex.ru"]

  spec.summary = "PayPal REST API"
  spec.description = "PayPal REST API with no dependencies."
  spec.homepage = "https://github.com/andreyruby/paypal-rest-api"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.3.0"

  spec.metadata["source_code_uri"] = spec.homepage
  spec.metadata["documentation_uri"] = "https://www.rubydoc.info/gems/paypal-rest-api"
  spec.metadata["changelog_uri"] = spec.homepage + "/blob/master/CHANGELOG.md"
  spec.metadata["rubygems_mfa_required"] = "true"

  spec.files = Dir["lib/**/*.rb"] << "VERSION" << "README.md"
  spec.require_paths = ["lib"]
end
