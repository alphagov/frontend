class HmrcManualController < ContentItemsController
  include Cacheable

  layout "manual"

  def show
    @presenter = ManualPresenter.new(content_item, is_hmrc_manual: true)
  end

  def updates
    @presenter = ManualUpdatesPresenter.new(content_item, is_hmrc_manual: true)
  end

  def section
    @presenter = HmrcManualSectionPresenter.new(content_item, is_hmrc_manual: true)
  end
end
