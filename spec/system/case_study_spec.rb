RSpec.describe "CaseStudy" do
  before do
    content_store_has_example_item("/government/case-studies/get-britain-building-carlisle-park", schema: :case_study)
    content_store_has_example_item("/government/case-studies/doing-business-in-spain", schema: :case_study, example: "doing-business-in-spain")
    content_store_has_example_item("/government/case-studies/doing-business-in-spain-without-image", schema: :case_study, example: "without-image")
    content_store_has_example_item("/government/case-studies/vdec-is-supporting-a-gbs-vaccine-to-prevent-newborn-deaths", schema: :case_study, example: "has-updates")
  end

  it_behaves_like "it has meta tags", "case_study", "doing-business-in-spain"
  it_behaves_like "it has meta tags for images", "case_study", "doing-business-in-spain"

  context "when visiting a Case Study page" do
    it "displays the case_study page" do
      visit "/government/case-studies/get-britain-building-carlisle-park"

      expect(page).to have_title("Get Britain Building: Carlisle Park - Case study - GOV.UK")
      within("head", visible: :hidden) do
        desc = page.find("meta[name=description]", visible: :hidden)
        expect(desc["content"]).to eq("Nearly 400 homes are set to be built on the site of a former tar distillery thanks to Gleeson Homes and HCA investment.")
      end

      expect(page).to have_css("h1", text: "Get Britain Building: Carlisle Park")
      expect(page).to have_text("Nearly 400 homes are set to be built on the site of a former tar distillery thanks to Gleeson Homes and HCA investment.")

      expect(page).to have_css(".gem-c-translation-nav")

      expect(page).to have_css("img[src*='s300_Christmas'][alt='Christmas']")
    end

    it "displays the metadata at the top of the page" do
      visit "/government/case-studies/vdec-is-supporting-a-gbs-vaccine-to-prevent-newborn-deaths"

      within first(".gem-c-metadata") do
        expect(page).to have_text("From: UK Health Security Agency")
        expect(page).to have_text("Published: 23 May 2024")
        expect(page).to have_text("Last updated: 16 July 2024")
      end
    end

    it "displays the page history at the bottom of the page" do
      visit "/government/case-studies/vdec-is-supporting-a-gbs-vaccine-to-prevent-newborn-deaths"

      within all(".gem-c-metadata")[1] do
        expect(page).to have_text("Last updated: 16 July 2024")
        expect(page).to have_text("16 July 2024")
        expect(page).to have_text("Added the VDEC form link.")
      end
    end

    it "displays a lead image on legacy case study" do
      visit "/government/case-studies/doing-business-in-spain"
      expect(page).to have_css("img[src*='s300_foto_UKTI'][alt='UKTI Spain']")
    end

    it "does not display a lead image if no lead image set on case study" do
      visit "/government/case-studies/doing-business-in-spain-without-image"

      expect(page).to have_css("h1", text: "Doing business in Spain")
      expect(page).to have_no_css("img")
    end

    context "when visiting a Withdrawn Case Study page" do
      it "displays the case_study page" do
        visit "/government/case-studies/doing-business-in-spain"

        expect(page).to have_title("[Withdrawn] Doing business in Spain - Case study - GOV.UK")
        expect(page).to have_css("h1", text: "Doing business in Spain")
        expect(page).to have_text("This case study was withdrawn on")
      end
    end

    context "when visiting a Case Study page which is translatable" do
      it "displays the case_study page" do
        visit "/government/case-studies/doing-business-in-spain"

        expect(page).to have_css(".gem-c-translation-nav")
      end
    end

    it "does not display a single page notification button" do
      visit "/government/case-studies/get-britain-building-carlisle-park"

      expect(page).to have_css("h1", text: "Get Britain Building: Carlisle Park")
      expect(page).to have_no_css(".gem-c-single-page-notification-button")
    end
  end
end
