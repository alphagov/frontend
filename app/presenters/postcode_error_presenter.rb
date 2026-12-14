class PostcodeErrorPresenter
  attr_reader :postcode_error

  def initialize(postcode_error)
    @postcode_error = postcode_error
  end

  def error_string
    I18n.t(error_key)
  end

  def error_key
    case postcode_error
    when Postcode::CrownDependencyPostcodeError
      "postcode_lookup.crown_dependency"
    when Postcode::NoResultsPostcodeError
      "postcode_lookup.no_results"
    when Postcode::NotFoundPostcodeError
      "postcode_lookup.not_recognised"
    else # in practice, this means Postcode::InvalidPostcodeError
      "postcode_lookup.invalid"
    end
  end
end
