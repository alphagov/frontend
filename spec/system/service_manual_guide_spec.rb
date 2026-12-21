RSpec.describe "Service Manual guide" do
  describe "GET /<document_type>/<slug>" do
    let(:content_store_response) { GovukSchemas::Example.find("service_manual_guide", example_name: "service_manual_guide") }
    let(:base_path) { content_store_response.fetch("base_path") }

    describe "with default content_store_response state" do
      before do
        stub_content_store_has_item(base_path, content_store_response)
        visit base_path
      end

      it "displays the page" do
        expect(page.status_code).to eq(200)
      end

      it "includes the meta description" do
        within("head", visible: :hidden) do
          desc = page.find("meta[name=description]", visible: :hidden)
          expect(desc["content"]).to eq(content_store_response["description"])
        end
      end

      it "service manual guide shows content owners" do
        within(".gem-c-metadata") do
          expect(page).to have_link("Agile delivery community")
        end
      end

      it "the breadcrumb contains the topic" do
        within(".gem-c-breadcrumbs") do
          expect(page).to have_link("Service manual")
          expect(page).to have_link("Agile")
        end
      end

      it "does not display the description for a normal guide" do
        expect(page).to have_no_css(".gem-c-lead-paragraph")
      end

      it "displays a link to give feedback" do
        expect(page).to have_link("Give feedback about this page")
      end
    end

    describe "with non-default content_store_response state" do
      context "when rendering the published dates component" do
        let(:content_store_response) { GovukSchemas::Example.find("service_manual_guide", example_name: "service_manual_guide") }

        before do
          content_store_response["details"]["first_public_at"] = "2015-01-01T15:00:00Z"
          stub_content_store_has_item(base_path, content_store_response)
          visit base_path
        end

        it "shows the time it was published if it has been published" do
          within(".govuk-grid-column-two-thirds .gem-c-metadata") do
            expect(page).to have_text("Published: 1 January 2015")
          end
        end

        it "displays the published date of the most recent change" do
          within(".govuk-grid-column-two-thirds .gem-c-metadata") do
            expect(page).to have_text("Last updated: 9 October 2015")
          end
        end

        it "displays the most recent change history for a guide" do
          within(".govuk-grid-column-two-thirds .gem-c-metadata") do
            expect(page).to have_text("This is our latest change")
          end
        end

        it "displays the change history for a guide" do
          within(".govuk-grid-column-two-thirds .gem-c-metadata") do
            expect(page).to have_text("This is another change")
            expect(page).to have_text("Guidance first published")
          end
        end

        it "omits the latest change and previous change if the guide has no history" do
          content_store_response["details"]["change_history"] = []
          stub_content_store_has_item(base_path, content_store_response)
          visit base_path

          within(".govuk-grid-column-two-thirds .gem-c-metadata") do
            expect(page).to have_no_text("Show all updates")
            expect(page).to have_no_css(".gem-c-details")
          end
        end
      end

      it "service manual guide does not show published by" do
        content_store_response = GovukSchemas::Example.find("service_manual_guide", example_name: "service_manual_guide_community")
        stub_content_store_has_item(base_path, content_store_response)
        visit base_path

        expect(page).to have_css("h1", text: content_store_response["title"])
        expect(page).to have_no_text("Published by")
      end

      it "displays the description for a point" do
        content_store_response = GovukSchemas::Example.find("service_manual_guide", example_name: "point_page")
        stub_content_store_has_item(base_path, content_store_response)
        visit base_path

        within(".gem-c-lead-paragraph") do
          expect(page).to have_text("Research to develop a deep knowledge of who the service users are")
        end
      end
    end
  end
end
