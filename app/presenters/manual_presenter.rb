class ManualPresenter < ContentItemPresenter
  include ManualMetadata

  attr_reader :is_hmrc_manual

  def initialize(content_item, is_hmrc_manual: false)
    super(content_item)
    @is_hmrc_manual = is_hmrc_manual
  end
end
