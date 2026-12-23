RSpec.describe "Document Collection" do
  it_behaves_like "it has meta tags", "document_collection", "document_collection"

  context "when visiting a document collection" do
    let(:content_item) { GovukSchemas::Example.find(:document_collection, example_name: "document_collection") }
    let(:base_path) { content_item["base_path"] }

    before { stub_content_store_has_item(base_path, content_item) }

    it "displays the title" do
      visit base_path

      expect(page).to have_title("National standards for driving and riding")
    end

    it "includes the description" do
      visit base_path

      expect(page).to have_text("The standards set out what it takes to be a safe and responsible driver and rider and provide training to drivers and riders.")
    end

    it "includes the meta description" do
      visit base_path

      within("head", visible: :hidden) do
        desc = page.find("meta[name=description]", visible: :hidden)
        expect(desc["content"]).to eq(content_item["description"])
      end
    end

    context "when there is page history" do
      let(:content_item) { GovukSchemas::Example.find(:document_collection, example_name: "document_collection_with_history") }

      it "displays the metadata at the top of the page" do
        visit base_path

        within first(".gem-c-metadata") do
          expect(page).to have_text("From: HM Treasury and Office of Financial Sanctions Implementation")
          expect(page).to have_text("Published: 11 October 2013")
          expect(page).to have_text("Last updated: 8 February 2016")
        end
      end

      it "displays the page history at the bottom of the page" do
        visit base_path

        within all(".gem-c-metadata")[1] do
          expect(page).to have_text("Last updated: 8 February 2016")
          expect(page).to have_text("8 February 2016")
          expect(page).to have_text("Liberia removed - Council Regulation (EC)")
        end
      end
    end

    context "when a body is provided" do
      let(:content_item) { GovukSchemas::Example.find(:document_collection, example_name: "document_collection_with_body") }

      it "renders the provided body" do
        visit base_path

        expect(page).to have_text("Each regime page provides a current list of asset freeze targets designated by the United Nations")
      end
    end

    it "renders a contents list, with one list item per document collection group" do
      visit base_path

      expect(page).to have_css(".gem-c-contents-list", text: "Contents")

      expect(page).to have_css(".gem-c-contents-list__list-item", count: 6)

      content_item["details"]["collection_groups"].each do |group|
        expect(page).to have_css("nav a", text: group["title"])
      end
    end

    context "when a document collection group is empty" do
      let(:content_item) do
        GovukSchemas::Example.find(:document_collection, example_name: "document_collection").tap do |item|
          item["details"]["collection_groups"] << { "title" => "Empty Group", "documents" => [] }
        end
      end

      it "does not present the empty group in the contents list" do
        visit base_path

        expect(page).to have_css(".gem-c-contents-list__list-item", count: 6)

        expect(page).to have_no_css("nav a", text: "Empty Group")
      end
    end

    context "when all document collection groups are empty" do
      context "when no headers are supplied" do
        let(:content_item) do
          GovukSchemas::Example.find(:document_collection, example_name: "document_collection").tap do |item|
            item["details"]["headers"] = []

            item["details"]["collection_groups"] = [
              {
                "body" => "<div class=\"empty group\">\n</div>",
                "documents" => [],
                "title" => "Empty Group",
              },
            ]
          end
        end

        it "does not render a contents list" do
          visit base_path

          expect(page).to have_css("h1", text: "National standards for driving and riding")
          expect(page).to have_no_css(".gem-c-contents-list")
        end
      end

      context "when h2 headers are supplied" do
        let(:content_item) do
          GovukSchemas::Example.find(:document_collection, example_name: "document_collection").tap do |item|
            item["details"]["headers"] = [
              { "id" => "one", "level" => 2, "text" => "One" },
              { "id" => "two", "level" => 2, "text" => "Two" },
              { "id" => "three", "level" => 2, "text" => "Three" },
            ]

            item["details"]["collection_groups"] = [
              {
                "body" => "<div class=\"empty group\">\n</div>",
                "documents" => [],
                "title" => "Empty Group",
              },
            ]
          end
        end

        it "renders a contents list" do
          visit base_path

          expect(page).to have_css(".gem-c-contents-list")
        end
      end
    end

    it "renders each collection group" do
      visit base_path

      content_item["details"]["collection_groups"].each do |group|
        expect(page).to have_css(".govuk-heading-m.govuk-\\!-font-size-27", text: group["title"])
      end

      within ".gem-c-contents-list-with-body" do
        expect(page).to have_css(".gem-c-govspeak", count: 6)
        expect(page).to have_css(".gem-c-document-list", count: 6)
      end
    end

    it "renders all collection documents" do
      visit base_path

      documents = content_item["links"]["documents"]

      documents.each do |doc|
        expect(page).to have_css(".gem-c-document-list__item-title", text: doc["title"])
      end

      expect(page).to have_css(".gem-c-document-list .gem-c-document-list__item", count: documents.count)

      document_lists = page.all(".gem-c-document-list")

      within document_lists[0] do
        list_items = page.all(".gem-c-document-list__item")
        within list_items[0] do
          expect(page).to have_text("16 March 2007")
          expect(page).to have_css('[datetime="2007-03-16T15:00:02+00:00"]')
          expect(page).to have_text("Guidance")
        end
      end
    end

    context "with a withdrawn collection" do
      let(:content_item) { GovukSchemas::Example.find(:document_collection, example_name: "document_collection_withdrawn") }

      it "displays the withdrawn title" do
        visit base_path

        expect(page).to have_css("title", text: "[Withdrawn]", visible: :hidden)
      end

      it "displays the withdrawn notice" do
        visit base_path

        within ".gem-c-notice" do
          expect(page).to have_text("This collection was withdrawn"), "is withdrawn"
          expect(page).to have_text("This information is now out of date.")
          expect(page).to have_css("time[datetime='#{content_item['withdrawn_notice']['withdrawn_at']}']")
        end
      end
    end

    context "with a historically political collection" do
      let(:content_item) { GovukSchemas::Example.find(:document_collection, example_name: "document_collection_political") }

      it "shows the historical/political banner" do
        visit base_path

        within ".govuk-notification-banner__content" do
          expect(page).to have_text("This was first published under the 2010 to 2015 Conservative and Liberal Democrat coalition government")
        end
      end
    end
  end
end
