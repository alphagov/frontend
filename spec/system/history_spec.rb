RSpec.describe "History page" do
  context "when visiting a history page" do
    let(:content_store_response) { GovukSchemas::Example.find("history", example_name: "history") }
    let(:base_path) { content_store_response.fetch("base_path") }

    before do
      stub_content_store_has_item(base_path, content_store_response)
      visit base_path
    end

    it "displays the title" do
      expect(page).to have_title("History of 10 Downing Street - GOV.UK")
      expect(page).to have_css("h1.gem-c-heading__text", text: content_store_response["title"])
    end

    it "displays breadcrumbs" do
      visit base_path

      expect(page).to have_css(".gem-c-breadcrumbs")
      within(".gem-c-breadcrumbs") do
        expect(page).to have_link("History of the UK Government", href: "/government/history")
      end
    end
  end
end
