require 'spec_helper'

describe Fastlane::Actions::CheckColorContrastAction do
  around do |example|
    Dir.mktmpdir { |folder| Dir.chdir(folder) { example.run } }
  end

  def color(red, green, blue, alpha: '1.000', space: 'srgb')
    { 'color-space' => space, 'components' => { 'red' => red, 'green' => green, 'blue' => blue, 'alpha' => alpha } }
  end

  def entry(value, appearance: nil, idiom: 'universal')
    result = { 'idiom' => idiom }
    result['appearances'] = [appearance] if appearance
    result['color'] = value if value
    result
  end

  def dark(value)
    entry(value, appearance: { 'appearance' => 'luminosity', 'value' => 'dark' })
  end

  def colorset(path, *entries)
    folder = "Assets.xcassets/#{path}.colorset"
    FileUtils.mkdir_p(folder)
    File.write("#{folder}/Contents.json", JSON.generate('colors' => entries, 'info' => { 'version' => 1 }))
  end

  def android(folder, colors)
    FileUtils.mkdir_p("res/#{folder}")
    items = colors.map { |name, value| "<color name=\"#{name}\">#{value}</color>" }.join
    File.write("res/#{folder}/colors.xml", "<?xml version=\"1.0\"?><resources>#{items}</resources>")
  end

  def run(pairs, **options)
    all = { pairs: pairs, **options }
    config = FastlaneCore::Configuration.create(described_class.available_options, all)
    described_class.run(config)
  end

  def run_ios(pairs, **options)
    run(pairs, asset_catalog: 'Assets.xcassets', fail_lane: false, **options)
  end

  def run_android(pairs, **options)
    run(pairs, android_res: 'res', fail_lane: false, **options)
  end

  def ratios(results)
    results.map { |result| [result[:mode], result[:ratio], result[:passed]] }
  end

  describe 'plain color values' do
    it 'measures known pairs' do
      results = run({ '#000' => '#FFFFFF', '#767676' => '#ffffff', '#1A73E8' => '#1a73e8' }, fail_lane: false)
      expect(results.map { |result| result[:ratio] }).to eq([21.0, 4.54, 1.0])
    end

    it 'does not round a failing pair up to the limit' do
      result = run({ '#777777' => '#FFFFFF' }, fail_lane: false).first
      expect(result).to include(ratio: 4.47, passed: false)
    end

    it 'checks one text color on several backgrounds' do
      expect(run({ '#000000' => ['#FFFFFF', '#FFFF00'] }).length).to eq(2)
    end

    it 'uses the limits of each level and text size' do
      pair = { '#767676' => '#FFFFFF' }
      expect(run(pair, level: 'AAA', fail_lane: false).first[:passed]).to be(false)
      expect(run(pair, level: 'aaa', large_text: true, fail_lane: false).first[:passed]).to be(true)
      expect(run({ '#949494' => '#FFFFFF' }, large_text: true).first[:passed]).to be(true)
    end
  end

  describe 'the lane' do
    it 'stops when a pair fails' do
      expect { run({ '#999999' => '#FFFFFF' }) }.to raise_error(FastlaneCore::Interface::FastlaneError, /Color pairs below 4.5:1: 1 of 1/)
    end

    it 'keeps the results after a failure' do
      begin
        run({ '#999999' => '#FFFFFF' })
      rescue FastlaneCore::Interface::FastlaneError
        nil
      end
      saved = Fastlane::Actions.lane_context[Fastlane::Actions::SharedValues::COLOR_CONTRAST_RESULTS]
      expect(saved.first[:text]).to eq('#999999')
    end

    [
      [{}, {}, /at least one pair/],
      [{ 'Brand' => '#FFFFFF' }, {}, /no color named Brand/],
      [{ '#12345' => '#FFFFFF' }, {}, /no color named #12345/],
      [{ '#GGGGGG' => '#FFFFFF' }, {}, /no color named #GGGGGG/],
      [{ '' => '#FFFFFF' }, {}, /no color named/],
      [{ '#000' => '#FFF' }, { level: 'B' }, /AA or AAA/],
      [{ '#000' => '#FFF' }, { asset_catalog: 'missing.xcassets' }, /no asset catalog/],
      [{ '#000' => '#FFF' }, { android_res: 'missing' }, /no res folder/]
    ].each do |pairs, options, message|
      it "explains the mistake in #{pairs} #{options}" do
        expect { run(pairs, **options) }.to raise_error(FastlaneCore::Interface::FastlaneError, message)
      end
    end
  end

  describe 'an asset catalog' do
    it 'reads the three ways Xcode writes a channel' do
      colorset('Hex', entry(color('0x1A', '0x73', '0xE8')))
      colorset('Numbers', entry(color('26', '115', '232')))
      colorset('Fractions', entry(color('0.102', '0.451', '0.910')))
      results = run_ios({ '#FFFFFF' => %w[Hex Numbers Fractions] })
      expect(results.map { |result| result[:ratio] }).to eq([4.5, 4.5, 4.5])
    end

    it 'checks dark mode when one of the colors has a dark variant' do
      colorset('Text', entry(color('0', '0', '0')))
      colorset('Theme/Background', entry(color('1.0', '1.0', '1.0')), dark(color('0x20', '0x20', '0x20')))
      expect(ratios(run_ios({ 'Text' => 'Background' }))).to eq([[:light, 21.0, true], [:dark, 1.28, false]])
    end

    it 'prefers the light variant over the one for any appearance' do
      light = entry(color('0', '0', '0'), appearance: { 'appearance' => 'luminosity', 'value' => 'light' })
      colorset('Text', entry(color('255', '255', '255')), light)
      expect(run_ios({ 'Text' => '#FFFFFF' }).first[:ratio]).to eq(21.0)
    end

    it 'ignores high contrast and single device variants' do
      high = entry(color('255', '255', '255'), appearance: { 'appearance' => 'contrast', 'value' => 'high' })
      phone = entry(color('255', '255', '255'), idiom: 'iphone')
      colorset('Text', phone, high, entry(color('0', '0', '0')))
      expect(ratios(run_ios({ 'Text' => '#FFFFFF' }))).to eq([[:light, 21.0, true]])
    end

    it 'reads gray and Display P3 colors' do
      gray = { 'color-space' => 'gray-gamma-22', 'components' => { 'white' => '0.000', 'alpha' => '1.000' } }
      colorset('Gray', entry(gray))
      colorset('Wide', entry(color('1.000', '1.000', '1.000', space: 'display-p3')))
      expect(run_ios({ 'Gray' => 'Wide' }).first[:ratio]).to eq(21.0)
    end

    it 'draws a translucent text color over its background' do
      colorset('Faded', entry(color('0', '0', '0', alpha: '0.500')))
      expect(run_ios({ 'Faded' => '#FFFFFF' }).first[:ratio]).to be_between(3.9, 4.0)
    end

    it 'refuses a translucent background' do
      colorset('Glass', entry(color('0', '0', '0', alpha: '0.500')))
      expect { run_ios({ '#FFFFFF' => 'Glass' }) }.to raise_error(FastlaneCore::Interface::FastlaneError, /translucent/)
    end

    it 'names a color set that it cannot read' do
      system = { 'platform' => 'ios', 'reference' => 'systemBlueColor' }
      colorset('System', entry(system))
      colorset('Broken', entry(nil))
      FileUtils.mkdir_p('Assets.xcassets/Text.colorset')
      File.write('Assets.xcassets/Text.colorset/Contents.json', 'not json')
      expect(FastlaneCore::UI).to receive(:important).with(/System was not read: a system color/)
      expect { run_ios({ 'System' => '#FFFFFF' }) }.to raise_error(FastlaneCore::Interface::FastlaneError, /no color named System/)
    end
  end

  describe 'Android resources' do
    it 'reads both modes and follows references' do
      android('values', 'ink' => '#FF000000', 'text' => '@color/ink', 'background' => '#FFF')
      android('values-night', 'ink' => '#FFFFFF', 'background' => '#121212')
      expect(ratios(run_android({ 'text' => 'background' }))).to eq([[:light, 21.0, true], [:dark, 18.73, true]])
    end

    it 'uses the alpha channel, which goes first on Android' do
      android('values', 'faded' => '#80000000', 'short' => '#8000')
      expect(run_android({ 'faded' => '#FFFFFF' }).first[:ratio]).to be_between(3.9, 4.0)
      expect(run_android({ 'short' => '#FFFFFF' }).first[:ratio]).to be_between(4.0, 4.6)
    end

    it 'reads item elements and ignores other resources' do
      FileUtils.mkdir_p('res/values')
      File.write('res/values/all.xml', '<resources><string name="text">hello</string><item name="text" type="color">#000000</item></resources>')
      expect(run_android({ 'text' => '#FFFFFF' }).first[:ratio]).to eq(21.0)
    end

    it 'does not hang on references that form a loop' do
      android('values', 'one' => '@color/two', 'two' => '@color/one')
      expect { run_android({ 'one' => '#FFFFFF' }) }.to raise_error(FastlaneCore::Interface::FastlaneError, /no color named one/)
    end

    it 'explains a color that exists only at night' do
      android('values-night', 'text' => '#FFFFFF')
      expect { run_android({ 'text' => '#000000' }) }.to raise_error(FastlaneCore::Interface::FastlaneError, /text has no light color/)
    end

    it 'survives a res folder without colors' do
      FileUtils.mkdir_p('res')
      expect(run_android({ '#000000' => '#FFFFFF' }).first[:ratio]).to eq(21.0)
    end
  end
end
