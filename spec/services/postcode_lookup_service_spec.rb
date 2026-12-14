RSpec.describe PostcodeLookupService do
  subject(:postcode_lookup) { described_class.new("SW1A 1AA") }

  let(:api_response) do
    {
      "results" => [
        { "latitude" => 51.0, "longitude" => -0.1, "address" => "1 local street", "local_custodian_code" => 440 },
        { "latitude" => 51.0, "longitude" => -0.1, "address" => "lamp-post", "local_custodian_code" => 7655 },
      ],
    }
  end
  let(:locations_api) { instance_double(GdsApi::LocationsApi, results_for_postcode: api_response) }

  before { allow(Frontend).to receive(:locations_api).and_return(locations_api) }

  describe "<initialization>" do
    context "when the postcode is blank" do
      subject(:postcode_lookup) { described_class.new("") }

      it "raises a LocationError" do
        expect { postcode_lookup }.to raise_error(LocationError)
      end
    end

    context "when the api returns a crown dependency flag" do
      before { allow(locations_api).to receive(:results_for_postcode).with(any_args).and_raise(GdsApi::HTTPNotFound.new(404, nil, nil, api_response.to_json)) }

      let(:api_response) do
        {
          "errors" => { "postcode" => ["No results found for given postcode"] },
          "postcode_category" => "CROWN_DEPENDENCY",
        }
      end

      it "raises a CrownDependencyPostcodeError error" do
        expect { postcode_lookup }.to raise_error(Postcode::CrownDependencyPostcodeError)
      end
    end

    context "when there are no valid results (excludes Ordnance Survey LCC)" do
      let(:api_response) do
        {
          "results" => [
            { "latitude" => 51.0, "longitude" => -0.1, "address" => "lamp-post", "local_custodian_code" => 7655 },
          ],
        }
      end

      it "raises a NoResultsPostcodeError error" do
        expect { postcode_lookup }.to raise_error(Postcode::NoResultsPostcodeError)
      end
    end

    context "when the api returns a not found" do
      before { allow(locations_api).to receive(:results_for_postcode).with(any_args).and_raise(GdsApi::HTTPNotFound.new(404)) }

      it "raises a NotFoundPostcodeError error" do
        expect { postcode_lookup }.to raise_error(Postcode::NotFoundPostcodeError)
      end
    end
  end

  describe "#addresses" do
    it "returns a map of discovered addresses with custodian codes in openstructs, except the ordnance survey one" do
      addresses = postcode_lookup.addresses

      expect(addresses.count).to eq(1)
      expect(addresses.first.address).to eq("1 local street")
      expect(addresses.first.local_custodian_code).to eq(440)
    end
  end

  describe "#local_custodian_codes" do
    it "returns discovered local_custodian codes, except the ordnance survey one" do
      expect(postcode_lookup.local_custodian_codes).to eq([440])
    end
  end
end
