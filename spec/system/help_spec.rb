RSpec.describe "Help" do
  describe "the help index page" do
    before do
      payload = {
        base_path: "/help",
        format: "special_route",
        title: "Help using GOV.UK",
        description: "",
        links: {},
      }
      stub_content_store_has_item("/help", payload)
    end

    it "renders the help index page correctly" do
      visit "/help"

      expect(page).to have_title("Help using GOV.UK")
    end

    it "includes the meta description" do
      visit "/help"

      within("head", visible: :hidden) do
        desc = page.find("meta[name=description]", visible: :hidden)
        expect(desc["content"]).to eq("Find out about GOV.UK, including the use of cookies, accessibility of the site, the privacy notice and terms and conditions of use.")
      end
    end
  end
end
