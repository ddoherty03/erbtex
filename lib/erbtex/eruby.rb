# frozen_string_literal: true

# Name space module for ErbTeX.
module ErbTeX
  # The delimiters used when ERBTEX_PATTERN is unset or empty.
  DEFAULT_PATTERN = '{: :}'

  # Return the template delimiters from ERBTEX_PATTERN, or DEFAULT_PATTERN,
  # as an opening and closing delimiter separated by a space.  Raise
  # ArgumentError unless there are exactly two.
  def self.template_pattern
    pattern = ENV.fetch('ERBTEX_PATTERN', '')
    pattern = DEFAULT_PATTERN if pattern.strip.empty?
    delimiters = pattern.split
    return delimiters.join(' ') if delimiters.size == 2

    raise ArgumentError,
          "ERBTEX_PATTERN must be an opening and a closing delimiter separated by a space, not #{pattern.inspect}"
  end

  # An Erubis engine that treats the delimiters in its :pattern option as
  # literal text.  Erubis itself interpolates them into a regular expression
  # unescaped, so delimiters such as '[[ ]]' or '.. ..' fail or match the
  # wrong text.
  class Eruby < ::Erubis::Eruby
    private

    # Erubis 2.7.0's Erubis::Basic::Converter#pattern_regexp, with the
    # delimiters escaped.  @prefix and @postfix keep the unescaped delimiters,
    # which Erubis writes out for the literal form, as in '{:% x :}' giving
    # '{: x :}'.
    def pattern_regexp(pattern)
      @prefix, @postfix = pattern.split
      prefix = Regexp.escape(@prefix)
      postfix = Regexp.escape(@postfix)
      /#{prefix}(=+|-|\#|%)?(.*?)([-=])?#{postfix}([ \t]*\r?\n)?/m
    end
  end
end
