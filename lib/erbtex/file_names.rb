# frozen_string_literal: true

# Name space module for ErbTeX.
module ErbTeX
  # Extensions erbtex recognizes on its input files, longest first.
  INPUT_EXTENSIONS = %w[.tex.erb .tex .erb].freeze

  # Given an arbitrary file name, parse it into its components in one go.  It
  # separates three parts of a filename: (1) the directory, if any, (2) the
  # base name (including such things as .configrc) which is considered a base
  # name rather than an extension, and (3) any extension.  The extension is
  # one of INPUT_EXTENSIONS, including the compound .tex.erb, if the name ends
  # with one; otherwise it is the last dot-suffix, so that a base name can
  # itself contain dots, as in report.2024.tex.erb.
  def self.parse_file_name(path)
    dir = path[%r{\A.*/}] || ''
    name = path.delete_prefix(dir)
    ext = INPUT_EXTENSIONS.find { |e| name.end_with?(e) && name.length > e.length }
    ext ||= File.extname(name)
    ext = nil if ext.empty?
    { dir: dir, base: name.delete_suffix(ext.to_s), ext: ext }
  end

  # Return the name of the input file based on the name given in the command
  # line.  Unless the name already ends with one of INPUT_EXTENSIONS, try
  # adding each of them in turn, as TeX tries adding .tex, so that both
  # 'report' and 'report.2024' find a matching .tex.erb, .tex, or .erb file.
  # If none exists, return the name exactly as given.
  def self.expand_input_file(input_file)
    return '' if input_file.nil? || input_file.strip.empty?
    return input_file if INPUT_EXTENSIONS.include?(parse_file_name(input_file)[:ext])

    candidates = INPUT_EXTENSIONS.map { |ext| "#{input_file}#{ext}" }
    candidates.find { |path| File.exist?(path) } || input_file
  end

  # Map the extension of the erbtex input file to the extension of the erubis
  # output file in the following order of preference:
  #
  # base.tex.erb -> base.tex
  # base.tex -> base.etx
  # base.erb -> base.tex
  # base.* -> base.tex
  def self.out_file_name(in_file)
    fn_parts = parse_file_name(in_file)
    in_base = fn_parts[:base]
    in_ext = fn_parts[:ext]

    out_ext =
      case in_ext
      when '.tex.erb'
        '.tex'
      when '.tex'
        '.etx'
      when '.erb'
        '.tex'
      else
        '.tex'
      end
    # Do not include the input directory, only output to current directory.
    "#{in_base}#{out_ext}"
  end
end
