ENV["PACT_DO_NOT_TRACK"] = "true"

require File.expand_path("../../../config/environment", __dir__)

require "pact/v2"
require "pact/v2/rspec"

require "pact/provider/rspec"
require "webmock/rspec"
require "gds_api/test_helpers/content_store"

Pact::V2::Provider::ProviderStateConfiguration.include(
  WebMock::API,
  WebMock::Matchers,
  GdsApi::TestHelpers::ContentStore,
)

# rubocop:disable RSpec/EmptyExampleGroup
RSpec.describe "Verify pacts from GDS API Adapter", :pact_v2 do
  http_pact_provider "Bank Holidays API", opts: {
    http_port: 9292,
    pact_uri: ENV["PACT_URI"],
    broker_url: ENV.fetch("PACT_BROKER_BASE_URL", "https://govuk-pact-broker-6991351eca05.herokuapp.com"),
    consumer_name: "GDS API Adapters",
    consumer_version_selectors: [
      { branch: ENV.fetch("PACT_CONSUMER_VERSION", "branch-main").delete_prefix("branch-") },
    ],
    log_level: :warn,
    logger: Rails.logger,
    fail_if_no_pacts_found: true,
  }

  provider_state "there is a list of all bank holidays" do
    set_up do
      content_item = {
        base_path: "/bank-holidays",
        schema_name: "calendar",
        document_type: "calendar",
      }

      stub_content_store_has_item("/bank-holidays", content_item)
    end
  end
end
# rubocop:enable RSpec/EmptyExampleGroup
