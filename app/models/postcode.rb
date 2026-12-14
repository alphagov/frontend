# Note that this file copies substantially from
# https://github.com/threedaymonk/uk_postcode/blob/dc0a6ac5aed5617e7c6b11c312cda7ccab1c674f/lib/uk_postcode/geographic_postcode.rb
# so we include the copyright / licence notice from that repo. Note that the licence
# is compatible with the licence for the entire repo, so does not cause any extra
# burdens on re-use except for including the additional copyright line.
#
# Copyright (c) 2010-2014 Paul Battley
#
# Permission is hereby granted, free of charge, to any person obtaining a copy
# of this software and associated documentation files (the "Software"), to deal
# in the Software without restriction, including without limitation the rights
# to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
# copies of the Software, and to permit persons to whom the Software is
# furnished to do so, subject to the following conditions:
#
# The above copyright notice and this permission notice shall be included in all
# copies or substantial portions of the Software.

class Postcode
  class PostcodeError < StandardError; end

  class CrownDependencyPostcodeError < PostcodeError; end
  class InvalidPostcodeError < PostcodeError; end
  class NoResultsPostcodeError < PostcodeError; end
  class NotFoundPostcodeError < PostcodeError; end

  GEOGRAPHIC_POSTCODE_PATTERN = /
    \A ( [A-PR-UWYZ01][A-HJ-Z0]? )     # area
    (?: ( [0-9IO][0-9A-HJKMNPR-YIO]? ) # district
      (?: \s* ( [0-9IO] )              # sector
        ( [ABD-HJLNPQ-Z]{2} )? )? )?   # unit
    \Z
  /ix

  def initialize(str)
    matched = GEOGRAPHIC_POSTCODE_PATTERN.match((str || "").strip)
    raise InvalidPostcodeError unless matched && matched.captures.compact.count == 4

    parts = (1..4).map { |i| matched[i] }
    @outcode = letters_only(parts[0]) + digits_only(parts[1])
    @incode = digits_only(parts[2]) + letters_only(parts[3])
  end

  def to_s
    "#{@outcode} #{@incode}"
  end

  def compressed
    @outcode + @incode
  end

private

  def letters_only(str)
    str.upcase.tr("10", "IO")
  end

  def digits_only(str)
    str.upcase.tr("IO", "10")
  end
end
