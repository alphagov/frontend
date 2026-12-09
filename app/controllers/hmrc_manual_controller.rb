class HmrcManualController < ContentItemsController
  include Cacheable

  layout "manual"

  def show
    @presenter = ManualPresenter.new(content_item)
  end

  def updates
    @presenter = ManualUpdatesPresenter.new(content_item)
  end

  def section
    @presenter = HmrcManualSectionPresenter.new(content_item)
  end
end
