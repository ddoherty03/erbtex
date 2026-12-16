# frozen_string_literal: true

# Name space module for ErbTeX.
module ErbTeX
  # The delimiters used when ERBTEX_PATTERN is unset or empty.
  DEFAULT_PATTERN = '{: :}'

  # Return the template delimiters from ERBTEX_PATTERN, or DEFAULT_PATTERN,
  # as a two-element array of the opening and closing delimiters.  Raise
  # ArgumentError unless there are exactly two.
  def self.template_pattern
    pattern = ENV.fetch('ERBTEX_PATTERN', '')
    pattern = DEFAULT_PATTERN if pattern.strip.empty?
    delimiters = pattern.split
    return delimiters if delimiters.size == 2

    raise ArgumentError,
          "ERBTEX_PATTERN must be an opening and a closing delimiter separated by a space, not #{pattern.inspect}"
  end

  # Return the regexp Erubi uses to find the template's tags.  It is Erubi's
  # default regexp with the delimiters escaped, so that they are matched as
  # literal text.
  def self.template_regexp(open, close)
    /#{Regexp.escape(open)}(={1,2}|-|\#|%)?(.*?)([-=])?#{Regexp.escape(close)}([ \t]*\r?\n)?/m
  end

  # Run the Ruby code in the template text and return the resulting TeX.
  # Errors and backtraces from the template name +filename+ and its line
  # numbers.  The literal form, as in `{:% x :}`, produces the unescaped
  # delimiters, as in `{: x :}`.
  def self.render_template(text, delimiters, filename)
    open, close = delimiters
    src = Erubi::Engine.new(
      text,
      regexp: template_regexp(open, close),
      literal_prefix: open,
      literal_postfix: close,
    ).src
    # Evaluating template code is erbtex's purpose.
    eval(src, TemplateContext.new.template_binding, filename, 1) # rubocop:disable Security/Eval
  end

  # The object a template runs in.  Methods the template defines with def
  # become methods of this class.
  class TemplateContext
    # A binding with no local variables, so that the template cannot see or
    # change erbtex's own variables.
    def template_binding
      binding
    end
  end
end
