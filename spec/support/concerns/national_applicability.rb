RSpec.shared_examples "it can have national applicability" do |document_type, example_name|
  content_store_response = GovukSchemas::Example.find(document_type, example_name:)
  it "knows it has national applicability" do
    expect(described_class.new(content_store_response).national_applicability).not_to be_nil
  end

  it "knows its national applicability information" do
    expected_national_applicability = content_store_response.dig("details", "national_applicability")&.deep_symbolize_keys

    expect(described_class.new(content_store_response).national_applicability).to eq(expected_national_applicability)
  end

  it "can count how many nations this document is applicable to" do
    expected_valid_nations_count = content_store_response.dig("details", "national_applicability").values.count { it["applicable"] }

    expect(described_class.new(content_store_response).valid_nations_count).to eq(expected_valid_nations_count)
  end
end
