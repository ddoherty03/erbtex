#! /usr/bin/env ruby
#
# frozen_string_literal: true

# A class for manipulating angles expressed as degrees, minutes, and seconds.
#
# Angles are normalized so that minutes and seconds are always in 0...60;
# only degrees can be negative, so -9.5 degrees is stored as -10 degrees,
# 30 minutes.  Arithmetic is done on the total number of arc-seconds.
class DMS
  include Comparable

  DEFAULT_PRECISION = 4

  # Set the number of decimal places shown for seconds and radians, for every
  # angle that does not set its own precision.
  def self.precision=(digits)
    @precision = Integer(digits)
  end

  def self.precision
    @precision || DEFAULT_PRECISION
  end

  def self.from_seconds(seconds)
    new(0, 0, seconds)
  end

  def self.from_radians(rad)
    from_seconds(rad * (180.0 / Math::PI) * 3600.0)
  end

  attr_accessor :degrees, :minutes, :seconds
  attr_writer :precision

  def initialize(deg, min = 0, sec = 0.0, precision: nil)
    @degrees = deg.to_i
    @minutes = min.to_i
    @seconds = sec.to_f
    @precision = precision
    normalize
  end

  def precision
    @precision || DMS.precision
  end

  def total_seconds
    (degrees * 3600) + (minutes * 60) + seconds
  end

  def to_s
    format("#{degrees}* #{minutes}' %0.*f''", precision, seconds)
  end

  def to_f
    total_seconds / 3600.0
  end

  def to_radians
    to_f * (Math::PI / 180.0)
  end

  # If degrees are at well-known values, express as radians
  # symbolically, using TeX notation
  def to_radians_tex
    return format('$%0.*f$', precision, to_radians) if seconds.nonzero? || minutes.nonzero?

    # This gets deg to 0 <= x < 360, even for negative values of degrees
    case degrees % 360
    when 0 then '$0$'
    when 30 then '$\\pi/6$'
    when 60 then '$\\pi/3$'
    when 90 then '$\\pi/2$'
    when 120 then '$2\\pi/3$'
    when 150 then '$5\\pi/6$'
    when 180 then '$\\pi$'
    when 210 then '$7\\pi/6$'
    when 240 then '$4\\pi/3$'
    when 270 then '$3\\pi/2$'
    when 300 then '$5\\pi/3$'
    when 330 then '$11\\pi/6$'
    else format('$%0.*f$', precision, to_radians)
    end
  end

  def to_tex
    format("$%02d^\\circ~%02d'~%02.*f''$", degrees, minutes, precision, seconds) # "
  end

  def -@
    DMS.from_seconds(-total_seconds)
  end

  def +@
    self
  end

  def <=>(other)
    return unless other.is_a?(DMS)

    total_seconds <=> other.total_seconds
  end

  def +(other)
    DMS.from_seconds(total_seconds + other.total_seconds)
  end

  def -(other)
    DMS.from_seconds(total_seconds - other.total_seconds)
  end

  def *(other)
    DMS.from_seconds(total_seconds * other)
  end

  def /(other)
    DMS.from_seconds(total_seconds / other.to_f)
  end

  # Let a number on the left of * multiply an angle, as in 3 * angle.
  def coerce(other)
    [self, other]
  end

  def sin
    Math.sin(to_radians)
  end

  def cos
    Math.cos(to_radians)
  end

  def tan
    Math.tan(to_radians)
  end

  def sec
    1.0 / Math.cos(to_radians)
  end

  def csc
    1.0 / Math.sin(to_radians)
  end

  def cotan
    1.0 / Math.tan(to_radians)
  end

  private

  # Ensure that seconds and minutes are 0 <= x < 60.  After normalization,
  # only degrees can be negative, which will represent a negative quantity.
  def normalize
    q, @seconds = seconds.divmod(60.0)
    q, @minutes = (minutes + q.to_i).divmod(60)
    @degrees += q
  end
end

if __FILE__ == $PROGRAM_NAME
  print "Fifty seconds in radians: #{DMS.new(0, 0, 50).to_radians}\n"
  print "One minute in radians: #{DMS.new(0, 1, 0).to_radians}\n"
  print "Fifty seconds in degrees: #{DMS.new(0, 0, 50).to_f}\n"
  print "One minute in degrees: #{DMS.new(0, 1, 0).to_f}\n"
  print "One-half PI radians in DMS: #{DMS.from_radians(Math::PI / 2.0)}\n"
end
