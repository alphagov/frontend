RSpec.describe "Publication" do
  include SchemaOrgHelpers
  include SinglePageNotificationHelpers

  it_behaves_like "it has meta tags", "statistical_data_set", "statistical_data_set"

  context "when visiting a publication" do
    let(:content_item) { GovukSchemas::Example.find(:publication, example_name: "publication") }
    let(:base_path) { content_item["base_path"] }

    before { stub_content_store_has_item(base_path, content_item) }

    it "displays the title" do
      visit base_path

      expect(page).to have_title("D17 9LY, Veolia ES (UK) Limited: environmental permit issued")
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

      expect(page).to have_text("View the permit issued for Leeming Biogas Facility, Leeming under the Industrial Emissions Directive.")
    end

    it "includes the body" do
      visit base_path

      expect(page).to have_text("The Environment Agency publish permits that they issue under the Industrial Emissions Directive (IED).")
    end

    it "renders metadata" do
      visit base_path

      within(".gem-c-metadata") do
        expect(page).to have_link("Environment Agency", href: "/government/organisations/environment-agency")
        expect(page).to have_link("The Rt Hon Sir Eric Pickles MP", href: "/government/people/eric-pickles")
        expect(page).to have_text("Published: 3 May 2016")
      end
    end

    it "has structured data for an Article" do
      visit base_path

      expect(find_schema_of_type("Article")).not_to be_nil
    end

    context "when there are featured and non-featured attachments" do
      let(:content_item) do
        GovukSchemas::Example.find(:publication, example_name: "publication-with-featured-attachments").tap do |example|
          example["details"]["attachments"] << {
            "accessible" => false,
            "alternative_format_contact_email" => "customerservices@publicguardian.gov.uk",
            "attachment_type" => "file",
            "content_type" => "application/pdf",
            "filename" => "veolia-permit.pdf",
            "id" => "violia-permit",
            "locale" => "en",
            "title" => "Permit: Veolia ES (UK) Limited",
            "url" => "https://assets.publishing.service.gov.uk/media/123abc/veolia-permit.zip",
          }
        end
      end

      it "does not render non-featured attachments" do
        visit base_path

        expect(page).to have_css("h1", text: "Number of ex-regular service personnel in FR20")
        expect(page).to have_no_text("Permit: Veolia ES (UK) Limited")
      end

      it "renders featured document attachments using components" do
        visit base_path

        within "#documents" do
          expect(page).to have_text("Number of ex-regular service personnel now part of FR20")
          expect(page).to have_css(".gem-c-attachment")
        end
      end
    end

    context "when there are no featured attachments" do
      let(:content_item) do
        GovukSchemas::Example.find(:publication, example_name: "publication-with-featured-attachments").tap do |example|
          example["details"]["featured_attachments"] = []
        end
      end

      it "doesn't render the documents section" do
        visit base_path

        expect(page).to have_css("h1", text: "Number of ex-regular service personnel in FR20")
        expect(page).to have_no_text("Documents")
      end
    end

    context "when the featured attachment is not accessible but an email is supplied" do
      let(:content_item) do
        GovukSchemas::Example.find(:publication, example_name: "publication-with-featured-attachments").tap do |example|
          example["details"]["attachments"].first["accessible"] = false
        end
      end

      it "renders the accessible format option" do
        visit base_path

        within "#documents" do
          expect(page).to have_text("Request an accessible format")
        end
      end

      it "adds GA4 tracking to the accessible format option" do
        visit base_path

        within "#documents" do
          attachments = page.find_all(".gem-c-attachment")

          expect(attachments.length).to eq(1)
          details = attachments.first.find(".govuk-details__summary")["data-ga4-event"]
          actual_tracking = JSON.parse(details)

          expect(actual_tracking["index_section_count"]).to eq(1)
        end
      end
    end

    context "when the featured attachment is not accessible and no email is supplied" do
      let(:content_item) do
        GovukSchemas::Example.find(:publication, example_name: "publication-with-featured-attachments").tap do |example|
          example["details"]["attachments"].first["accessible"] = false
          example["details"]["attachments"].first["alternative_format_contact_email"] = nil
        end
      end

      it "does not render the accessible format option" do
        visit base_path

        within "#documents" do
          expect(page).to have_no_text("Request an accessible format")
        end
      end
    end

    context "when the featured attachment is accessible and an email is supplied" do
      let(:content_item) { GovukSchemas::Example.find(:publication, example_name: "publication-with-featured-attachments") }

      it "does not render the accessible format option" do
        visit base_path

        within "#documents" do
          expect(page).to have_no_text("Request an accessible format")
        end
      end
    end

    context "when attachments are external links" do
      let(:content_item) do
        GovukSchemas::Example.find(:publication, example_name: "publication-with-featured-attachments").tap do |example|
          example["details"]["attachments"].first["url"] = "https://example.com"
          example["details"]["attachments"].first["attachment_type"] = "external"
        end
      end

      it "renders them as external links, not files" do
        visit base_path

        within "#documents" do
          expect(page).to have_link("Number of ex-regular service personnel now part of FR20", href: "https://example.com")
          expect(page).to have_no_text("PDF")
        end
      end
    end

    context "with a withdrawn publication" do
      let(:content_item) { GovukSchemas::Example.find(:publication, example_name: "withdrawn_publication") }

      it "displays the withdrawn title" do
        visit base_path

        expect(page).to have_css("title", text: "[Withdrawn]", visible: :hidden)
      end

      it "displays the withdrawn notice" do
        visit base_path

        within ".gem-c-notice" do
          expect(page).to have_text("This publication was withdrawn")
          expect(page).to have_text("This information is now out of date.")
          expect(page).to have_css("time[datetime='#{content_item['withdrawn_notice']['withdrawn_at']}']")
        end
      end
    end

    context "with a historically political publication" do
      let(:content_item) { GovukSchemas::Example.find(:publication, example_name: "political_publication") }

      it "shows the historical/political banner" do
        visit base_path

        within ".govuk-notification-banner__content" do
          expect(page).to have_text("This was first published under the 2010 to 2015 Conservative and Liberal Democrat coalition government")
        end
      end
    end

    context "when viewing a national statistics publication" do
      let(:content_item) { GovukSchemas::Example.find(:publication, example_name: "statistics_publication") }

      it "shows a logo" do
        visit base_path

        within ".statistics-accredited" do
          expect(page).to have_css('img[alt="Accredited official statistics"]')
          expect(page).to have_css('.gem-c-figure__image[src^="/assets/frontend/accredited-official-statistics"]')
        end
      end

      it "has structured data for a Dataset" do
        visit base_path

        expect(find_schema_of_type("Dataset")).not_to be_nil
      end
    end

    context "when visiting a publication that applies to a set of nations with alternative URLs" do
      let(:content_store_response) { GovukSchemas::Example.find("publication", example_name: "statistics_publication") }

      it "displays a devolved nations component with links to alternative URLs" do
        expect(page).to have_devolved_nations_component("Applies to England", [
          {
            text: "Publication for Northern Ireland",
            alternative_url: "http://www.dsdni.gov.uk/index/stats_and_research/stats-publications/stats-housing-publications/housing_stats.htm",
          },
          {
            text: "Publication for Scotland",
            alternative_url: "http://www.scotland.gov.uk/Topics/Statistics/Browse/Housing-Regeneration/HSfS",
          },
          {
            text: "Publication for Wales",
            alternative_url: "http://wales.gov.uk/topics/statistics/headlines/housing2012/121025/?lang=en",
          },
        ])
      end
    end

    it "renders with the single page notification button on English language pages" do
      visit base_path

      expect(page).to have_css(".gem-c-single-page-notification-button")

      buttons = page.all("button[data-ga4-link]")
      expected_tracking_top = single_page_notification_button_ga4_tracking(1, "Top")
      actual_tracking_top = JSON.parse(buttons.first["data-ga4-link"])

      expect(actual_tracking_top).to eq(expected_tracking_top)

      expected_tracking_bottom = single_page_notification_button_ga4_tracking(2, "Footer")
      actual_tracking_bottom = JSON.parse(buttons.last["data-ga4-link"])

      expect(actual_tracking_bottom).to eq(expected_tracking_bottom)
    end

    context "when the publication is in Welsh" do
      let(:content_item) do
        GovukSchemas::Example.find(:publication, example_name: "publication").tap do |example|
          example["locale"] = "cy"
        end
      end

      it "does not render the single page notification button" do
        visit base_path

        expect(page).to have_css("h1", text: "D17 9LY, Veolia ES (UK) Limited: environmental permit issued")
        expect(page).to have_no_css(".gem-c-single-page-notification-button")
      end

      it "renders metadata date in Welsh" do
        visit base_path

        within(".gem-c-metadata") do
          expect(page).to have_text("3 Mai 2016")
        end
      end

      it "shows the published date in the footer in Welsh" do
        visit base_path

        within(".gem-c-metadata") do
          expect(page).to have_text("Cyhoeddwyd: 3 Mai 2016")
        end
      end
    end

    context "when the page has a change history" do
      let(:content_item) { GovukSchemas::Example.find(:publication, example_name: "best-practice-form-2") }

      it "displays the metadata at the top of the page" do
        visit base_path

        within first(".gem-c-metadata") do
          expect(page).to have_text("From: Driver and Vehicle Standards Agency")
          expect(page).to have_text("Published: 23 November 2013")
          expect(page).to have_text("Last updated: 18 May 2015")
        end
      end

      it "displays the page history at the bottom of the page" do
        visit base_path

        within all(".gem-c-metadata")[1] do
          expect(page).to have_text("Last updated: 18 May 2015")
          expect(page).to have_text("15 January 2014")
          expect(page).to have_text("Updated the application form.")
        end
      end
    end
  end
end
