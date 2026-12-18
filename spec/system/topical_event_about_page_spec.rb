RSpec.describe "Topical Event About Page" do
  let(:content_store_response) { GovukSchemas::Example.find("topical_event_about_page", example_name: "topical_event_about_page") }
  let(:base_path) { content_store_response.fetch("base_path") }

  before do
    stub_content_store_has_item(base_path, content_store_response)
    visit base_path
  end

  describe "basic page information" do
    it "has a page title" do
      expect(page).to have_title(content_store_response["title"])
    end

    it "has a lead paragraph taken from the description" do
      expect(page).to have_text(content_store_response["title"])
    end

    it "has body text" do
      expect(page).to have_text("The risk of Ebola to the UK remains low. The virus is only transmitted by direct contact with the blood or bodily fluids of an infected person.")
    end

    it "displays breadcrumbs" do
      expect(page).to have_css(".gem-c-breadcrumbs")
      within(".gem-c-breadcrumbs") do
        expect(page).to have_link("Ebola virus: UK government response", href: "/government/topical-events/ebola-virus-government-response")
      end
    end
  end

  describe "contents list" do
    context "when headers are present" do
      it "has a contents list" do
        expect(page).to have_css(".gem-c-contents-list", text: "Contents")

        expected_headers = [
          { text: "Response in the UK", id: "response-in-the-uk" },
          { text: "Response in Africa", id: "response-in-africa" },
          { text: "Advice for travellers", id: "advice-for-travellers" },
        ]

        within ".gem-c-contents-list" do
          expected_headers.each do |heading|
            selector = "a[href=\"##{heading[:id]}\"]"
            text = heading.fetch(:text)
            expect(page).to have_selector(selector)
            expect(page).to have_selector(selector, text:)
          end
        end
      end
    end

    context "when headers are not present" do
      let(:content_store_response) { GovukSchemas::Example.find("topical_event_about_page", example_name: "slim") }

      it "doesn't have a contents list" do
        expect(page).to have_no_css(".contents-list.contents-list-dashed")
      end
    end
  end
end
