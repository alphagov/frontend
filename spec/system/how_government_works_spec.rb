RSpec.describe "How Government Works" do
  context "when visiting /government/how-government-works" do
    let(:content_item) { GovukSchemas::Example.find(:how_government_works, example_name: "reshuffle-mode-off") }
    let(:base_path) { content_item["base_path"] }

    before { stub_content_store_has_item(base_path, content_item) }

    it "displays the title" do
      visit base_path

      expect(page).to have_title("How government works")
    end

    it "includes the meta description" do
      visit base_path

      within("head", visible: :hidden) do
        desc = page.find("meta[name=description]", visible: :hidden)
        expect(desc["content"]).to eq(content_item["description"])
      end
    end

    it "displays the current prime minister" do
      visit base_path

      expect(page).to have_text(content_item.dig("links", "current_prime_minister", 0, "title"))
    end

    it "displays the count of ministers" do
      visit base_path

      expect(page).to have_css(".gem-c-big-number", text: /#{content_item.dig('details', 'ministerial_role_counts', 'prime_minister')}.+Prime Minister/m)
      expect(page).to have_css(".gem-c-big-number", text: /#{content_item.dig('details', 'ministerial_role_counts', 'cabinet_ministers')}.+Cabinet ministers/m)
      expect(page).to have_css(".gem-c-big-number", text: /#{content_item.dig('details', 'ministerial_role_counts', 'other_ministers')}.+Other ministers/m)
      expect(page).to have_css(".gem-c-big-number", text: /#{content_item.dig('details', 'ministerial_role_counts', 'total_ministers')}.+Total ministers/m)
    end

    it "displays the count of departments" do
      visit base_path

      expect(page).to have_css(".gem-c-big-number", text: /#{content_item.dig('details', 'department_counts', 'ministerial_departments')}.+Ministerial departments/m)
      expect(page).to have_css(".gem-c-big-number", text: /#{content_item.dig('details', 'department_counts', 'non_ministerial_departments')}.+Non-ministerial departments/m)
      expect(page).to have_css(".gem-c-big-number", text: /#{content_item.dig('details', 'department_counts', 'agencies_and_other_public_bodies')}.+Agencies and other public bodies/m)
    end

    context "when reshuffle mode is on" do
      let(:content_item) { GovukSchemas::Example.find(:how_government_works, example_name: "reshuffle-mode-on") }

      it "does not display the count of minister" do
        visit base_path

        expect(page).to have_title("How government works")
        expect(page).to have_no_css(".gem-c-big-number", text: /Prime Minister/m)
        expect(page).to have_no_css(".gem-c-big-number", text: /Cabinet ministers/m)
        expect(page).to have_no_css(".gem-c-big-number", text: /Other ministers/m)
        expect(page).to have_no_css(".gem-c-big-number", text: /Total ministers/m)
      end
    end
  end
end
