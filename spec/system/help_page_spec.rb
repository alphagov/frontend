RSpec.describe "HelpPage" do
  before do
    content_store_has_example_item("/help/about-govuk", schema: :help_page, example: "about-govuk")
    content_store_has_example_item("/help/cookie-details", schema: :help_page, example: "cookie-details")
  end

  it_behaves_like "it has meta tags", "help_page", "about-govuk"

  it "includes the meta description" do
    visit "/help/about-govuk"

    within("head", visible: :hidden) do
      desc = page.find("meta[name=description]", visible: :hidden)
      expect(desc["content"]).to eq("GOV.UK is the best place to find government services and information for citizens and businesses, guidance for professionals, government policy")
    end
  end

  context "when visiting 'help/:slug'" do
    it "displays the help page using a content item" do
      visit "/help/about-govuk"

      expect(page).to have_title("About GOV.UK - GOV.UK")
      expect(page).to have_css("h1", text: "About GOV.UK")
      expect(page).to have_text("GOV.UK is the website for the UK government. It’s the best place to find government services and information.")
    end
  end

  context "when visiting '/help/cookie-details'" do
    it "sets noindex meta tag" do
      visit "/help/cookie-details"

      expect(page).to have_css('meta[name="robots"][content="noindex"]', visible: :hidden)
    end

    it "does not render with the single page notification button" do
      visit "/help/cookie-details"

      expect(page).to have_title("Details about cookies on GOV.UK - GOV.UK")
      expect(page).to have_no_css(".gem-c-single-page-notification-button")
    end
  end

  it "shows metadata" do
    visit "/help/about-govuk"

    expect(page).to have_text("Last updated: 27 September 2023")
  end
end
