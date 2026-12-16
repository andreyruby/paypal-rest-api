# frozen_string_literal: true

require "open3"
require "rbconfig"

RSpec.describe "PaypalAPI::VERSION" do # rubocop:disable RSpec/DescribeClass
  # Bundler loads the gemspec, which requires the version file, so check
  # in a separate Ruby process without Bundler, as an application loads the gem.
  it "is defined after requiring the gem" do
    lib = File.expand_path("../../../lib", __dir__)
    version = File.read(File.expand_path("../../../VERSION", __dir__)).strip

    output, status = Bundler.with_unbundled_env do
      Open3.capture2e(RbConfig.ruby, "-I", lib, "-e", 'require "paypal-rest-api"; print PaypalAPI::VERSION')
    end

    expect(status).to be_success, output
    expect(output).to eq version
  end
end
