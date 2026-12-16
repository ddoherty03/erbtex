# frozen_string_literal: true

require './lib/erbtex/version'

Gem::Specification.new do |gem|
  gem.name = 'erbtex'
  gem.license = 'MIT'
  gem.version = ErbTeX::VERSION
  gem.platform = Gem::Platform::RUBY
  gem.homepage = 'https://github.com/ddoherty03/erbtex'
  gem.authors = ['Daniel E. Doherty']
  gem.email = 'ded@ddoherty.net'
  gem.summary = 'Preprocesses TeX and LaTeX files with erubi for ruby.'
  gem.description = 'erbtex will act just like pdflatex except that it will
                     process ruby fragments between {: and :} markers,
                     greatly expanding the ability to generate
                     automated TeX and LaTeX documents.'
  # Ship the library, executable, examples, and user documentation, but not
  # development files.  The example PDFs are left out for size; erbtex
  # rebuilds them from the example sources.
  gem.files = %x(git ls-files -z -- lib bin examples README.md CHANGELOG.md LICENCE)
                .split("\0").grep_v(/\.pdf\z/)
  gem.executables   = %x(git ls-files -- bin/*).split("\n").map { |f| File.basename(f) }
  gem.require_paths = ['lib']

  gem.required_ruby_version = '>= 3.3'

  gem.add_dependency 'erubi', '~> 1.13'
end
