# frozen_string_literal: true

require 'shellwords'
require 'erubi'

require 'erbtex/version'
require 'erbtex/command_line'
require 'erbtex/template'
require 'erbtex/runner'
require 'erbtex/file_names'

# Gem Overview (extracted from README.org by gem_docs)
#
# * Introduction
# ~erbtex~ is a ruby gem that provides the ~erbtex~ command line program that
# pre-processes TeX and LaTeX source files with ruby's [[https://github.com/jeremyevans/erubi][erubi]] and then passes
# the resulting file along to a real TeX program for compilation.  This
# allows your TeX or LaTeX documents to do arbitrary calculations using
# Ruby code when doing so in LaTeX would be infeasible.
#
# For example, the [[file:examples/TrigTable.tex][trigonometry table source]] uses Ruby to compute
# and format the values, while LaTeX lays out the table across multiple pages.
# [[file:examples/TrigTable.pdf][View the typeset output (PDF)]] for the complete 32-page table.
#
# Here is an excerpt from the first page:
#
# [[file:examples/TrigTable-preview.png]]
module ErbTeX
end
