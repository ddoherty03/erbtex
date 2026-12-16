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

    it 'keeps the directory when no matching file exists' do
      expect(ErbTeX.expand_input_file('tmp/missing')).to eq('tmp/missing')
    end

    it 'keeps the directory for an existing file with no extension' do
      FileUtils.touch('tmp/junk')
      expect(ErbTeX.expand_input_file('tmp/junk')).to eq('tmp/junk')
    end

    it 'prefers .tex.erb, then .tex, then .erb' do
      FileUtils.touch(%w[tmp/junk.tex.erb tmp/junk.tex tmp/junk.erb])
      expect(ErbTeX.expand_input_file('tmp/junk')).to eq('tmp/junk.tex.erb')
      FileUtils.rm('tmp/junk.tex.erb')
      expect(ErbTeX.expand_input_file('tmp/junk')).to eq('tmp/junk.tex')
    end

    it 'adds an extension to a name whose base contains dots' do
      FileUtils.touch('tmp/report.2024.tex.erb')
      expect(ErbTeX.expand_input_file('tmp/report.2024')).to eq('tmp/report.2024.tex.erb')
    end

    it 'does not add an extension to a name that already has an input extension' do
      FileUtils.touch(%w[tmp/junk.tex tmp/junk.tex.erb])
      expect(ErbTeX.expand_input_file('tmp/junk.tex')).to eq('tmp/junk.tex')
    end
  end
end

module ErbTeX
  describe '.parse_file_name' do
    {
      'file.tex.erb' => { dir: '', base: 'file', ext: '.tex.erb' },
      'report.2024.tex.erb' => { dir: '', base: 'report.2024', ext: '.tex.erb' },
      'chapter-1.2.tex' => { dir: '', base: 'chapter-1.2', ext: '.tex' },
      'v1.0.erb' => { dir: '', base: 'v1.0', ext: '.erb' },
      'a/b.c/doc.tex.erb' => { dir: 'a/b.c/', base: 'doc', ext: '.tex.erb' },
      'sub/foo' => { dir: 'sub/', base: 'foo', ext: nil },
      '.configrc' => { dir: '', base: '.configrc', ext: nil },
      'x/.hidden.tex' => { dir: 'x/', base: '.hidden', ext: '.tex' },
      'foo.tar.gz' => { dir: '', base: 'foo.tar', ext: '.gz' }
    }.each do |path, parts|
      it "parses #{path}" do
        expect(ErbTeX.parse_file_name(path)).to eq(parts)
      end
    end
  end

  describe '.out_file_name' do
    {
      'file.tex.erb' => 'file.tex',
      'file.tex' => 'file.etx',
      'file.erb' => 'file.tex',
      'file.arb' => 'file.tex',
      'report.2024.tex.erb' => 'report.2024.tex',
      'chapter-1.2.tex' => 'chapter-1.2.etx',
      'v1.0.erb' => 'v1.0.tex',
      'sub.dir/doc.tex.erb' => 'doc.tex'
    }.each do |in_file, out_file|
      it "maps #{in_file} to #{out_file}" do
        expect(ErbTeX.out_file_name(in_file)).to eq(out_file)
      end
    end
  end
end
