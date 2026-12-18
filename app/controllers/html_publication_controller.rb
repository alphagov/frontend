class HtmlPublicationController < ContentItemsController
  include Cacheable
  layout "header_sidebar_content"

  def show
    @content_item_presenter = HtmlPublicationPresenter.new(content_item)
  end
end
