RSpec.describe "Hmrc manual" do
  let(:content_item) { GovukSchemas::Example.find(:hmrc_manual, example_name: "vat-government-public-bodies") }
  let(:base_path) { content_item["base_path"] }

  context "when visiting a HMRC manual page" do
    before do
      stub_content_store_has_item(base_path, content_item)
      visit base_path
    end

    it "displays the title" do
      expect(page).to have_title(content_item["title"])
    end

    it "includes the meta description" do
      within("head", visible: :hidden) do
        desc = page.find("meta[name=description]", visible: :hidden)
        expect(desc["content"]).to eq(content_item["description"])
      end
    end

    it "displays the description" do
      expect(page).to have_text(content_item["description"])
    end

    it "displays the manual type" do
      within "#manual-title" do
        expect(page).to have_text(I18n.t("formats.manuals.hmrc_manual_type"))
      end
    end

    it "renders the relevant metadata" do
      within("[class*='gem-c-inverse-header']") do
        expect(page).to have_text("From: HM Revenue & Customs")
        expect(page).to have_link("HM Revenue & Customs", href: "/government/organisations/hm-revenue-customs")
        expect(page).to have_text("Published: 11 February 2015")
        expect(page).to have_text("Updated: 11 February 2015")
      end
    end

    it "renders search box" do
      within(".gem-c-search") do
        expect(page).to have_text("Search this manual")
      end
    end

    it "renders 'Summary' title if description field is present" do
      expect(page).to have_css("h2", text: "Summary")
    end

    it "renders contents title heading" do
      expect(page).to have_css("h2", text: "Contents")
    end

    it "renders sections title heading" do
      expect(page).to have_css("h3", text: "Historic updates")
    end

    it "renders section groups" do
      child_section_groups = page.all(".subsection-collection .section-list")
      expect(child_section_groups.count).to eq(2)
    end

    it "renders child section groups" do
      child_section_groups = page.all(".subsection-collection .section-list")

      within child_section_groups[0] do
        first_group_children = page.all("li")
        expect(first_group_children.count).to eq(9)

        within first_group_children[0] do
          expect(page).to have_link("Introduction: contents", href: "/hmrc-internal-manuals/vat-government-and-public-bodies/vatgpb1000")
          expect(page).to have_text("VATGPB1000")
        end
      end

      within child_section_groups[1] do
        section_group_children = page.all("li")
        expect(section_group_children.count).to eq(1)

        within section_group_children[0] do
          expect(page).to have_link("VAT Government and public bodies: update index", href: "/hmrc-internal-manuals/vat-government-and-public-bodies/vatgpbupdate001")
          expect(page).to have_text("VATGPBUPDATE001")
        end
      end
    end

    context "when a section group has no child sections" do
      let(:content_item) do
        item = GovukSchemas::Example.find(:hmrc_manual, example_name: "vat-government-public-bodies")

        item["details"]["child_section_groups"] = [
          {
            "title" => "Some section group title 1",
            "child_sections" => [],
          },
          {
            "title" => "Some section group title 2",
            "child_sections" => [
              {
                "section_id" => "VATGPB1000",
                "title" => "Introduction: contents",
                "description" => "",
                "base_path" => "/hmrc-internal-manuals/vat-government-and-public-bodies/vatgpb1000",
              },
            ],
          },
        ]

        item
      end

      let(:base_path) { content_item["base_path"] }

      before do
        stub_content_store_does_not_have_item("/hmrc-internal-manuals")
        stub_content_store_has_item(base_path, content_item)
        visit base_path
      end

      it "does not render section groups with no sections inside" do
        expect(page).to have_no_text("Some section group title 1")
        expect(page).to have_text("Some section group title 2")
      end
    end

    context "when a section group title is blank" do
      let(:content_item) do
        item = GovukSchemas::Example.find(:hmrc_manual, example_name: "vat-government-public-bodies")

        item["details"]["child_section_groups"] = [
          {
            "title" => "  ",
            "child_sections" => [
              {
                "section_id" => "VATGBP1000",
                "title" => "Introduction: contents",
                "description" => "",
                "base_path" => "/hmrc-internal-manuals/vat-government-and-public-bodies/vatgpb1000",
              },
            ],
          },
        ]

        item
      end

      before do
        stub_content_store_has_item(base_path, content_item)
        visit base_path
      end

      it "does not render an empty section heading" do
        expect(page).to have_no_css("h3", text: /^\s*$/)
      end
    end
  end

  context "when visiting a HMRC manual updates page" do
    let(:updates_path) { "#{base_path}/updates" }

    before do
      stub_content_store_has_item(updates_path, content_item)
      visit updates_path
    end

    it "renders the page correctly" do
      expect(page).to have_title("Updates - #{content_item['title']}")
    end

    it "renders one content container" do
      expect(page).to have_css("#content", count: 1)
    end

    it "renders the metadata" do
      within(".gem-c-metadata--inverse") do
        expect(page).to have_text("From:")
        expect(page).to have_link("HM Revenue & Customs", href: "/government/organisations/hm-revenue-customs")
        expect(page).to have_text("Published: 11 February 2015")
        expect(page).to have_text("Updated:")
      end
    end

    it "renders a search box" do
      within(".gem-c-search") do
        expect(page).to have_text("Search this manual")
      end
    end

    it "renders a back link" do
      expect(page).to have_link("Back to contents", href: base_path)
    end

    it "renders change note updates in the accordion" do
      expect(page).to have_css(".gem-c-accordion")

      accordion_sections = page.all(".govuk-accordion__section")
      expect(accordion_sections.count).to eq 2

      within accordion_sections[0] do
        expect(page).to have_link("Police authorities: summary of activities: liabilities T to Z", href: "/hmrc-internal-manuals/vat-government-and-public-bodies/vatgpb5390")
        expect(page).to have_text("Updated content")
      end

      within accordion_sections[1] do
        expect(page).to have_link("Police authorities: summary of activities: liabilities I to M", href: "/hmrc-internal-manuals/vat-government-and-public-bodies/vatgpb5350")
        expect(page).to have_text("Updated content")
      end
    end
  end
end
