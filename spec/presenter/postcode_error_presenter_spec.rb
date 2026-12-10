RSpec.describe PostcodeErrorPresenter do
  subject(:postcode_error_presenter) { described_class.new(error) }

  describe "#error_string" do
    context "with a CrownDependencyPostcodeError" do
      let(:error) { Postcode::CrownDependencyPostcodeError.new }

      it "returns an appropriate string" do
        expect(postcode_error_presenter.error_string).to eq("This finder does not have results for councils in Isle of Man, Jersey or Guernsey.")
      end
    end

    context "with a InvalidPostcodeError" do
      let(:error) { Postcode::InvalidPostcodeError.new }

      it "returns an appropriate string" do
        expect(postcode_error_presenter.error_string).to eq("Enter a valid postcode.")
      end
    end

    context "with a NoResultsPostcodeError" do
      let(:error) { Postcode::NoResultsPostcodeError.new }

      it "returns an appropriate string" do
        expect(postcode_error_presenter.error_string).to eq("There are no results for this postcode.")
      end
    end

    context "with a NotFoundPostcodeError" do
      let(:error) { Postcode::NotFoundPostcodeError.new }

      it "returns an appropriate string" do
        expect(postcode_error_presenter.error_string).to eq("Enter a valid postcode. This finder may not have results for new postcodes.")
      end
    end
  end
end
