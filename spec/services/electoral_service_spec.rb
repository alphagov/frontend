RSpec.describe ElectoralService do
  include ElectionHelpers

  subject(:electoral_service) { described_class.new(postcode:) }

  let(:postcode) { "NW14DU" }
  let!(:postcode_stub) { stub_api_postcode_lookup(postcode, status:) }

  describe "#make_request" do
    context "when election service not available" do
      let(:status) { 500 }

      it "retries once before raising an InternalClientError" do
        with_electoral_api_url do
          expect { electoral_service.make_request }.to raise_error(RestClient::InternalServerError)
        end

        expect(postcode_stub).to have_been_requested.twice
      end
    end

    context "when postcode not found" do
      let(:status) { 404 }

      it "raises a NotFound immediately" do
        with_electoral_api_url do
          expect { electoral_service.make_request }.to raise_error(RestClient::NotFound)
        end

        expect(postcode_stub).to have_been_requested.once
      end
    end

    context "when postcode invalid" do
      let(:status) { 400 }

      it "raises a BadRequest immediately" do
        with_electoral_api_url do
          expect { electoral_service.make_request }.to raise_error(RestClient::BadRequest)
        end

        expect(postcode_stub).to have_been_requested.once
      end
    end

    context "when details are found" do
      let(:response) { { "hello" => "there" } }
      let!(:postcode_stub) { stub_api_postcode_lookup(postcode, response: response.to_json, status:) }
      let(:status) { 200 }

      it "does not raise an error, and sets the body" do
        with_electoral_api_url do
          expect { electoral_service.make_request }.not_to raise_error
        end

        expect(electoral_service.body).to eq(response)
      end
    end

    context "when querying with a uprn" do
      subject(:electoral_service) { described_class.new(uprn:) }

      let(:response) { { "hello" => "there" } }
      let(:status) { 200 }
      let(:uprn) { "12345" }
      let!(:uprn_stub) { stub_api_address_lookup(uprn, response: response.to_json, status:) }

      it "does not raise an error, and sets the body" do
        with_electoral_api_url do
          expect { electoral_service.make_request }.not_to raise_error
        end

        expect(electoral_service.body).to eq(response)
        expect(uprn_stub).to have_been_requested.once
      end
    end

    describe "caching" do
      let(:response) { { "hello" => "there" } }
      let!(:postcode_stub) { stub_api_postcode_lookup(postcode, response: response.to_json, status:) }
      let(:status) { 200 }

      around do |example|
        previous_cache = Rails.cache
        Rails.cache = ActiveSupport::Cache::MemoryStore.new
        example.run
        Rails.cache = previous_cache
      end

      it "caches results of the lookup" do
        with_electoral_api_url do
          electoral_service.make_request
          electoral_service.make_request
        end

        expect(postcode_stub).to have_been_requested.once
      end
    end
  end
end
