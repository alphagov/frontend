class ElectoralController < ContentItemsController
  include Cacheable

  BASE_PATH_OF_EXISTING_CONTACT_LOCAL_ERO_SERVICE = "/contact-electoral-registration-office".freeze

  layout "header_content_sidebar"

  rescue_from RestClient::InternalServerError, with: :error_503

  def show
    @content_item_presenter = LocalTransactionPresenter.new(content_item)
    return render :index unless params[:postcode] || params[:uprn]

    set_postcode_or_uprn

    elections_api.make_request
    @presenter = ElectoralPresenter.new(elections_api.body)

    render @presenter.show_picker? ? :address_picker : :results
  rescue Postcode::InvalidPostcodeError => e
    @error_message = PostcodeErrorPresenter.new(e).error_string
    render :index
  rescue Uprn::InvalidUprnError
    location_error = LocationError.new("invalidUprnFormat")
    @error_message = I18n.t(location_error.message, **location_error.message_args)
    render :index
  rescue RestClient::BadRequest
    location_error = LocationError.new(@postcode.present? ? "invalidPostcodeFormat" : "invalidUprnFormat")
    @error_message = I18n.t(location_error.message, **location_error.message_args)
    render :index
  rescue RestClient::NotFound
    location_error = LocationError.new(@postcode.present? ? "validPostcodeNoElectionsMatch" : "validUprnNoElectionsMatch")
    @error_message = I18n.t(location_error.message, **location_error.message_args)
    render :index
  end

private

  def content_item_path
    BASE_PATH_OF_EXISTING_CONTACT_LOCAL_ERO_SERVICE
  end

  def set_postcode_or_uprn
    if params[:uprn]
      @uprn = Uprn.new(params[:uprn])
    else
      @postcode = Postcode.new(params[:postcode])
    end
  end

  def elections_api
    @elections_api ||= if @postcode.present?
                         ElectoralService.new(postcode: @postcode.compressed)
                       else
                         ElectoralService.new(uprn: @uprn.to_s)
                       end
  end
end
