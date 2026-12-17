describe('Webchat', function () {
  const GOVUK = window.GOVUK

  const CHILD_BENEFIT_API_URL = 'https://hmrc-uk.digital.nuance.com/tagserver/launch/agentAvailability?agentGroupID=10006859&siteID=10006719&businessUnitID=19001235'

  const INSERTION_HOOK = '<div class="js-webchat" data-availability-url="' + CHILD_BENEFIT_API_URL + '" data-open-url="' + CHILD_BENEFIT_API_URL + '" data-redirect="true">' +
    '<div class="js-webchat-advisers-error">Error</div>' +
    '<div class="js-webchat-advisers-unavailable govuk-!-display-none">Unavailable</div>' +
    '<div class="js-webchat-advisers-busy govuk-!-display-none">Busy</div>' +
    '<div class="js-webchat-advisers-available govuk-!-display-none">' +
      'Available, <div class="js-webchat-open-button">chat now</div>' +
    '</div>' +
  '</div>'
  let $advisersUnavailable
  let $advisersBusy
  let $advisersAvailable
  let $advisersError

  const jsonNormalised = function (status, response) {
    return {
      status: 200,
      response: '{"status":"' + status + '","response":"' + response + '"}'
    }
  }

  const jsonNormalisedAvailable = jsonNormalised('success', 'AVAILABLE')
  const jsonNormalisedUnavailable = jsonNormalised('success', 'UNAVAILABLE')
  const jsonNormalisedBusy = jsonNormalised('success', 'BUSY')
  const jsonNormalisedError = [404, {}, '404 not found']

  let fixture
  let webchat

  beforeEach(function () {
    jasmine.Ajax.install()
    fixture = document.createElement('div')
    fixture.innerHTML = INSERTION_HOOK
    document.body.appendChild(fixture)
    $advisersUnavailable = fixture.querySelector('.js-webchat-advisers-unavailable')
    $advisersBusy = fixture.querySelector('.js-webchat-advisers-busy')
    $advisersAvailable = fixture.querySelector('.js-webchat-advisers-available')
    $advisersError = fixture.querySelector('.js-webchat-advisers-error')
  })

  afterEach(function () {
    jasmine.Ajax.uninstall()
    document.body.removeChild(fixture)
  })

  describe('on valid application locations', function () {
    function mount () {
      webchat = new GOVUK.Modules.Webchat(fixture.querySelector('.js-webchat'))
      webchat.init()
    }

    it('should poll for availability', function () {
      spyOn(XMLHttpRequest.prototype, 'open').and.callThrough()
      spyOn(XMLHttpRequest.prototype, 'send').and.callThrough()
      mount()
      expect(
        XMLHttpRequest.prototype.open
      ).toHaveBeenCalledWith('GET', CHILD_BENEFIT_API_URL, true)
    })

    it('should inform user whether advisors are available', function () {
      mount()
      jasmine.Ajax.requests.mostRecent().respondWith(jsonNormalisedAvailable)
      expect($advisersAvailable.classList.contains('govuk-!-display-none')).toBe(false)

      expect($advisersBusy.classList.contains('govuk-!-display-none')).toBe(true)
      expect($advisersError.classList.contains('govuk-!-display-none')).toBe(true)
      expect($advisersUnavailable.classList.contains('govuk-!-display-none')).toBe(true)
    })

    it('should inform user whether advisors are unavailable', function () {
      mount()
      jasmine.Ajax.requests.mostRecent().respondWith(jsonNormalisedUnavailable)
      expect($advisersUnavailable.classList.contains('govuk-!-display-none')).toBe(false)

      expect($advisersAvailable.classList.contains('govuk-!-display-none')).toBe(true)
      expect($advisersBusy.classList.contains('govuk-!-display-none')).toBe(true)
      expect($advisersError.classList.contains('govuk-!-display-none')).toBe(true)
    })

    it('should inform user whether advisors are busy', function () {
      mount()
      jasmine.Ajax.requests.mostRecent().respondWith(jsonNormalisedBusy)
      expect($advisersBusy.classList.contains('govuk-!-display-none')).toBe(false)

      expect($advisersAvailable.classList.contains('govuk-!-display-none')).toBe(true)
      expect($advisersError.classList.contains('govuk-!-display-none')).toBe(true)
      expect($advisersUnavailable.classList.contains('govuk-!-display-none')).toBe(true)
    })

    it('should inform user whether there was an error', function () {
      mount()
      jasmine.Ajax.requests.mostRecent().respondWith(jsonNormalisedError)

      expect($advisersError.classList.contains('govuk-!-display-none')).toBe(false)

      expect($advisersAvailable.classList.contains('govuk-!-display-none')).toBe(true)
      expect($advisersBusy.classList.contains('govuk-!-display-none')).toBe(true)
      expect($advisersUnavailable.classList.contains('govuk-!-display-none')).toBe(true)
    })

    it('attaches the event listener to the button if it exists', function () {
      webchat = new GOVUK.Modules.Webchat(fixture.querySelector('.js-webchat'))
      spyOn(webchat, 'handleOpenChat')
      webchat.init()
      const button = fixture.querySelector('.js-webchat-open-button')
      button.click()
      expect(webchat.handleOpenChat).toHaveBeenCalled()
    })
  })
})
