# frozen_string_literal: true

require 'rake'
require 'sassc'

load File.expand_path('../../../lib/tasks/swagger_ui.rake', __dir__)

RSpec.describe GrapeSwaggerRails::SwaggerUiCss do
  def compress(css)
    SassC::Engine.new(css, style: :compressed).render
  end

  describe '.sassc_compatible' do
    it 'upper-cases min() and max() with mixed units' do
      css = '.a{max-height:min(60vh,800px);width:max(10%,2rem)}'
      expect { compress(css) }.to raise_error(SassC::SyntaxError)
      expect(described_class.sassc_compatible(css)).to eq '.a{max-height:MIN(60vh,800px);width:MAX(10%,2rem)}'
      expect { compress(described_class.sassc_compatible(css)) }.not_to raise_error
    end

    it 'upper-cases relative color syntax in a feature query' do
      css = '@supports (not (color:rgb(from red r g b))){*{--a:solid}}'
      expect { compress(css) }.to raise_error(SassC::SyntaxError)
      expect(described_class.sassc_compatible(css)).to eq '@supports (not (color:RGB(from red r g b))){*{--a:solid}}'
      expect { compress(described_class.sassc_compatible(css)) }.not_to raise_error
    end

    it 'upper-cases other relative color functions' do
      css = '.a{color:oklch( from red l c h);background:hsla(from blue h s l / 50%)}'
      expect(described_class.sassc_compatible(css)).to eq(
        '.a{color:OKLCH( from red l c h);background:HSLA(from blue h s l / 50%)}'
      )
    end

    it 'leaves other functions and identifiers untouched' do
      css = '.a{color:rgb(1,2,3);background:rgba(0,0,0,.5);--from:red;width:calc(100% - 1px);x:my-min(1px)}'
      expect(described_class.sassc_compatible(css)).to eq css
    end
  end
end
