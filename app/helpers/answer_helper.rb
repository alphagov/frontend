module AnswerHelper
  BUSINESS_COMPARISON_HEADING = "h2#compare-the-differences-between-a-sole-trader-and-a-limited-company".freeze

  def answer_body_with_set_up_business_video(body)
    return body unless show_set_up_business_video?

    fragment = Nokogiri::HTML5.fragment(body)
    comparison_heading = fragment.at_css(BUSINESS_COMPARISON_HEADING)
    return body unless comparison_heading

    comparison_heading.add_previous_sibling(render("answer/set_up_business_video"))
    fragment.to_html
  end
end
