class FindLocalCouncilController < ContentItemsController
  include Cacheable

  skip_before_action :set_locale
  skip_before_action :verify_authenticity_token, only: [:find]

  layout "header_content_sidebar"
  BASE_PATH = "/find-local-council".freeze

  def index
    @content_item_presenter = FindLocalCouncilPresenter.new(content_item)
  end

  def find
    @content_item_presenter = FindLocalCouncilPresenter.new(content_item)
    # get location info, raising a LocationError if there's a problem
    postcode_lookup = PostcodeLookupService.new(params[:postcode])

    if postcode_lookup.local_custodian_codes.count == 1
      # if location simple, look up authority details and redirect there.
      local_authority = LocalAuthority.from_local_custodian_code(postcode_lookup.local_custodian_codes.first)
      redirect_to "#{BASE_PATH}/#{local_authority.slug}"
    else
      # if location ambiguous, point to multiple authorities
      @address_list_presenter = AddressListPresenter.new(postcode_lookup.addresses)
      render :multiple_authorities
    end
  rescue LocationError => e
    @error_message = I18n.t(e.message, **e.message_args)
    @postcode = params[:postcode]
    render :index
  rescue Postcode::PostcodeError => e
    @error_message = PostcodeErrorPresenter.new(e).error_string
    @postcode = params[:postcode]
    render :index
  end

  def multiple_authorities
    redirect_to "#{BASE_PATH}/#{params[:authority_slug]}"
  end

  def result
    @content_item_presenter = FindLocalCouncilPresenter.new(content_item)
    @local_authority = LocalAuthority.from_slug(params[:authority_slug])

    if @local_authority.tier == "county"
      redirect_to "/find-local-council"
    elsif @local_authority.parent.blank?
      render :one_council
    else
      @county = @local_authority.parent
      @district = @local_authority

      render :district_and_county_council
    end
  end

private

  def content_item_path
    BASE_PATH
  end
end
