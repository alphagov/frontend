class PlaceController < ContentItemsController
  include Previewable
  include Cacheable

  skip_before_action :verify_authenticity_token, only: [:find]
  helper_method :postcode_provided?, :postcode

  INVALID_POSTCODE = "invalidPostcodeError".freeze
  NO_LOCATION = "validPostcodeNoLocation".freeze

  layout "header_content_sidebar"

  def show
    @content_item_presenter = PlacePresenter.new(content_item)
    render :show, locals: { results_anchor: "results" }
  end

  def find
    @content_item_presenter = PlacePresenter.new(content_item)
    location_err = location_error
    if location_err
      @error_message = I18n.t(location_err.message, **location_err.message_args)
    end

    if postcode_provided? && places_manager_response.addresses_returned?
      @options = places_manager_response.addresses.each.map do |address|
        { text: address["address"], value: address["local_authority_slug"] }
      end
      @change_path = place_path(slug: params[:slug])
      @onward_path = place_find_path(slug: params[:slug], anchor: "results")
      @postcode = postcode
      return render :multiple_authorities
    end

    if postcode_provided? && places_manager_response.places_found?
      @content_item_presenter = PlacePresenter.new(content_item, places_manager_response.places)
    end

    render :show, locals: { results_anchor: "results" }
  rescue Postcode::InvalidPostcodeError => e
    @error_message = PostcodeErrorPresenter.new(e).error_string
    @postcode = params[:postcode]
    render :show, locals: { results_anchor: "results" }
  end

private

  def postcode_provided?
    params[:postcode].present? && request.post?
  end

  def postcode
    Postcode.new(params[:postcode]).to_s
  end

  def local_authority_slug
    params[:local_authority_slug]
  end

  def location_error
    return LocationError.new(INVALID_POSTCODE) unless postcode_provided?
    return LocationError.new(INVALID_POSTCODE) if places_manager_response.invalid_postcode?

    LocationError.new(NO_LOCATION) if places_manager_response.places_not_found? && !places_manager_response.addresses_returned?
  end

  def places_manager_response
    @places_manager_response ||= places_from_places_manager
  end

  def places_from_places_manager
    places_manager_response = Frontend.places_manager_api.places_for_postcode(
      content_item.place_type,
      postcode,
      Frontend::PLACES_MANAGER_QUERY_LIMIT,
      local_authority_slug,
    )
    places_manager_response_from_data(postcode, places_manager_response, nil)
  rescue GdsApi::HTTPErrorResponse => e
    raise e unless PlacesManagerResponse.handled_error?(e)

    places_manager_response_from_data(postcode, nil, e)
  end

  def places_manager_response_from_data(postcode, places_manager_response, error)
    return PlacesManagerResponse.new(postcode, [], [], error) if error

    places_manager_data = places_manager_response.to_hash
    places = []
    addresses = []

    if places_manager_data["status"] == "ok"
      places = places_manager_data["places"]
    else
      addresses = places_manager_data["addresses"]
    end
    PlacesManagerResponse.new(postcode, places, addresses, error)
  end
end
