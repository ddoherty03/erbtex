# frozen_string_literal: true

require 'spec_helper'

module ErbTeX
  describe 'expand input file' do
    before do
      FileUtils.mkdir_p('tmp') unless Dir.exist?('tmp')
      FileUtils.rm_f Dir.glob('tmp/*')
    end

    after do
      FileUtils.rm_rf('tmp')
    end

    it 'expands file name with no extension and .tex existing' do
      FileUtils.touch('tmp/junk.tex')
      expect(ErbTeX.expand_input_file('tmp/junk')).to eq('tmp/junk.tex')
    end

    it 'expands file name with no extension and .tex.erb existing' do
      FileUtils.touch('tmp/junk.tex.erb')
      expect(ErbTeX.expand_input_file('tmp/junk'))
        .to eq('tmp/junk.tex.erb')
    end

    it 'expands file name with no extension and .erb existing' do
      FileUtils.touch('tmp/junk.erb')
      expect(ErbTeX.expand_input_file('tmp/junk'))
        .to eq('tmp/junk.erb')
    end

    it 'expands file name with .tex extension and .tex existing' do
      FileUtils.touch('tmp/junk.tex')
      expect(ErbTeX.expand_input_file('tmp/junk.tex'))
        .to eq('tmp/junk.tex')
    end

    it 'expands file name with .tex extension and not existing' do
      FileUtils.rm_rf('tmp/junk.tex') if File.exist?('tmp/junk.tex')
      expect(ErbTeX.expand_input_file('tmp/junk.tex'))
        .to eq('tmp/junk.tex')
    end

    it 'returns an empty name for a nil, empty, or whitespace-only file name' do
      expect([nil, '', '  '].map { |name| ErbTeX.expand_input_file(name) }).to eq(['', '', ''])
    end

    it 'expands file name with funny extension and not existing' do
      expect(ErbTeX.expand_input_file('tmp/junk.arb'))
        .to eq('tmp/junk.arb')
    end
  end
end
