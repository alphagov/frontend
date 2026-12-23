RSpec.describe "Statistical Data Set" do
  it_behaves_like "it has meta tags", "statistical_data_set", "statistical_data_set"

  context "when visiting a statistical data set" do
    let(:content_item) { GovukSchemas::Example.find(:statistical_data_set, example_name: "statistical_data_set") }
    let(:base_path) { content_item["base_path"] }

    before { stub_content_store_has_item(base_path, content_item) }

    it "displays the title" do
      visit base_path

      expect(page).to have_title("Olympics (TSGB10)")
    end

    it "includes the meta description" do
      visit base_path

      within("head", visible: :hidden) do
        desc = page.find("meta[name=description]", visible: :hidden)
        expect(desc["content"]).to eq(content_item["description"])
      end
    end

    it "includes the description" do
      visit base_path

      expect(page).to have_text("Statistics focusing on transport data relating to the 2012 Olympic and Paralympic period, compared to the same period in the previous year.")
    end

    it "includes the body" do
      visit base_path

      expect(page).to have_text("This is not intended to be a comprehensive review of transport performance in London or Great Britain during the Games")
    end

    it "renders metadata" do
      visit base_path

      within(".gem-c-metadata") do
        expect(page).to have_text("Department for Transport")
        expect(page).to have_text("Published: 13 December 2012")
      end
    end

    it "renders with contents list" do
      visit base_path

      expect(page).to have_contents_list([
        { text: "Olympics", id: "olympics" },
        { text: "Table TSGB1001", id: "table-tsgb1001" },
        { text: "Table TSGB1002", id: "table-tsgb1002" },
        { text: "Table TSGB1003", id: "table-tsgb1003" },
        { text: "Table TSGB1004", id: "table-tsgb1004" },
        { text: "Table TSGB1005", id: "table-tsgb1005" },
      ])
    end

    context "when the page has history" do
      let(:content_item) { GovukSchemas::Example.find(:statistical_data_set, example_name: "statistical_data_set_with_block_attachments") }

      it "displays the metadata at the top of the page" do
        visit base_path

        within first(".gem-c-metadata") do
          expect(page).to have_text("From: Department for Business, Innovation & Skills and Skills Funding Agency")
          expect(page).to have_text("Published: 7 November 2014")
          expect(page).to have_text("Last updated: 9 November 2016")
        end
      end

      it "displays the page history at the bottom of the page" do
        visit base_path

        within all(".gem-c-metadata")[1] do
          expect(page).to have_text("Last updated: 9 November 2016")
          expect(page).to have_text("7 November 2014")
          expect(page).to have_text("Apprenticeship vacancy tables for November 2014 uploaded")
        end
      end
    end

    context "with a withdrawn statistical data set" do
      let(:content_item) { GovukSchemas::Example.find(:statistical_data_set, example_name: "statistical_data_set_withdrawn") }

      it "displays the withdrawn title" do
        visit base_path

        expect(page).to have_css("title", text: "[Withdrawn]", visible: :hidden)
      end

      it "displays the withdrawn notice" do
        visit base_path

        within ".gem-c-notice" do
          expect(page).to have_text("This statistical data set was withdrawn"), "is withdrawn"
          expect(page).to have_text("Local area walking and cycling in England: 2014 to 2015")
          expect(page).to have_css("time[datetime='#{content_item['withdrawn_notice']['withdrawn_at']}']")
        end
      end
    end

    context "with a historically political data set" do
      let(:content_item) { GovukSchemas::Example.find(:statistical_data_set, example_name: "statistical_data_set_political") }

      it "shows the historical/political banner" do
        visit base_path

        within ".govuk-notification-banner__content" do
          expect(page).to have_text("This was first published under the 2010 to 2015 Conservative and Liberal Democrat coalition government")
        end
      end
    end
  end
end
