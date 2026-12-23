RSpec.describe "Answer" do
  include SchemaOrgHelpers

  before do
    content_store_has_example_item("/gwasanaethau-ar-lein-cymraeg-cthem", schema: :answer, example: "answer")
    content_store_has_example_item("/contact-hmrc", schema: :answer, example: "answer-english-hmrc")
  end

  context "when visiting an answer page" do
    it "renders answer title and body" do
      visit "/gwasanaethau-ar-lein-cymraeg-cthem"

      expect(page).to have_title("Gwasanaethau ar-lein Cyllid a Thollau EM yn y Gymraeg")
      expect(page).to have_css("h1", text: "Gwasanaethau ar-lein Cyllid a Thollau EM yn y Gymraeg")
      expect(page).to have_text("Bydd angen cod cychwyn arnoch i ddechrau defnyddio’r holl wasanaethau hyn, ac eithrio TAW. Anfonir hwn atoch cyn pen saith diwrnod gwaith ar ôl i chi gofrestru. Os ydych chi’n byw dramor, gall gymryd hyd at 21 diwrnod i gyrraedd.")
    end

    it "includes the meta description" do
      visit "/gwasanaethau-ar-lein-cymraeg-cthem"

      within("head", visible: :hidden) do
        desc = page.find("meta[name=description]", visible: :hidden)
        expect(desc["content"]).to eq("Gallwch ddefnyddio’r gwasanaethau canlynol gan Gyllid a Thollau Ei Mawrhydi (CThEM) ar-lein yn y Gymraeg - Hunanasesu, TAW, Treth Gorfforaeth, Talu Wrth Ennill Ar-lein i gyflogwyr, Elusennau Ar-lein, Toll Peiriannau Hapchwarae")
      end
    end

    it "renders related links correctly" do
      visit "/gwasanaethau-ar-lein-cymraeg-cthem"

      first_related_link = {
        title: "Gwasanaethau ar-lein",
        url: "https://online.hmrc.gov.uk/login?lang=cym",
      }

      within(".gem-c-related-navigation") do
        expect(page).to have_css(".gem-c-related-navigation__section-link--other[href=\"#{first_related_link[:url]}\"]", text: first_related_link[:title])
      end
    end

    it "renders FAQ structured data" do
      visit "/gwasanaethau-ar-lein-cymraeg-cthem"

      faq_schema = find_schema_of_type("FAQPage")

      expect(faq_schema["name"]).to eq("Gwasanaethau ar-lein Cyllid a Thollau EM yn y Gymraeg")
      expect(faq_schema["mainEntity"]).not_to eq([])
    end

    it "does not display a single page notification button" do
      visit "/gwasanaethau-ar-lein-cymraeg-cthem"

      expect(page).to have_css("h1", text: "Gwasanaethau ar-lein Cyllid a Thollau EM yn y Gymraeg")
      expect(page).to have_no_css(".gem-c-single-page-notification-button")
    end

    it "renders english answer page correctly" do
      visit "/contact-hmrc"

      expect(page).to have_title("Contact HMRC - GOV.UK")
      expect(page).to have_css("h1", text: "Contact HMRC")
      expect(page).to have_text("Get contact details if you have a query about")
    end
  end

  context "when visiting the Set up a business answer" do
    include GovukAbTesting::RspecHelpers

    let(:comparison_id) { "compare-the-differences-between-a-sole-trader-and-a-limited-company" }

    before do
      GovukAbTesting.configure do |config|
        config.acceptance_test_framework = :capybara
      end

      content_item = GovukSchemas::Example.find("answer", example_name: "answer-english-hmrc")
      content_item["base_path"] = "/set-up-business"
      content_item["title"] = "Set up a business"
      content_item["details"]["body"] = <<~HTML
        <h2 id="limited-companies">Limited companies</h2>
        <p>You can find out more about <a href="/limited-company-formation">setting up a limited company</a>.</p>
        <h2 id="#{comparison_id}">Compare the differences between a sole trader and a limited company</h2>
        <p>This table shows the main differences between being a sole trader and a limited company.</p>
      HTML

      stub_content_store_has_item("/set-up-business", content_item)
    end

    it "inserts the video and collapsed transcript between the Publisher sections for B" do
      with_variant(HmrcVideo: "B") do
        visit "/set-up-business"

        expect(page).to have_css(
          "h2#limited-companies + p + h2 + .app-c-set-up-business-video + h2##{comparison_id}",
        )

        within(".app-c-set-up-business-video") do
          expect(page).to have_link(
            "What is the difference between a sole trader and a limited company?",
            href: "https://www.youtube.com/watch?v=FybyiPOniz4",
          )
          expect(page).to have_text("GOV.UK • 3 minutes 7 seconds")
          expect(page).to have_css("details:not([open]) summary", text: "Transcript")
          expect(page).to have_css(
            ".govuk-details__text",
            text: "If you want to start your own business",
            visible: :all,
          )
        end
      end
    end

    %w[A Z].each do |variant|
      it "renders the Publisher body for #{variant}" do
        with_variant(HmrcVideo: variant) do
          visit "/set-up-business"

          expect(page).to have_css("h2#limited-companies + p + h2##{comparison_id}")
          expect(page).to have_no_css(".app-c-set-up-business-video")
        end
      end
    end

    it "falls back to Z without an assignment" do
      visit "/set-up-business"

      expect(page).to have_css("h1", text: "Set up a business")
      expect(page).to have_no_css(".app-c-set-up-business-video")
      assert_page_tracked_in_ab_test("HmrcVideo", "Z")
    end

    it "scopes the experiment to the Set up a business answer" do
      setup_ab_variant("HmrcVideo", "B")

      visit "/contact-hmrc"

      expect(page).to have_css("h1", text: "Contact HMRC")
      expect(page).to have_no_css(".app-c-set-up-business-video")
      assert_response_not_modified_for_ab_test("HmrcVideo")
      expect(page).to have_no_css(
        'meta[name="govuk:ab-test"][content^="HmrcVideo:"]',
        visible: :all,
      )
    end

    it "shows the video and transcript in draft preview without applying the experiment" do
      setup_ab_variant("HmrcVideo", "A")

      visit "/set-up-business?token=some-token"

      within(".app-c-set-up-business-video") do
        expect(page).to have_link("What is the difference between a sole trader and a limited company?")
        expect(page).to have_css("details:not([open]) summary", text: "Transcript")
      end

      assert_response_not_modified_for_ab_test("HmrcVideo")
      expect(page).to have_no_css(
        'meta[name="govuk:ab-test"][content^="HmrcVideo:"]',
        visible: :all,
      )
    end
  end
end
