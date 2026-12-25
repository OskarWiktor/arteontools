# frozen_string_literal: true

require "minitest/autorun"
require "tmpdir"
require_relative "../lib/jekyll-arteontools"

class WidgetTest < Minitest::Test
  Widget = Jekyll::ArteonTools::Widget
  OptionError = Jekyll::ArteonTools::OptionError

  def build(content, config = {})
    Dir.mktmpdir do |dir|
      File.write(File.join(dir, "index.md"), "---\nlayout: null\ntool: px-to-rem\n#{config.delete(:front)}---\n#{content}\n")
      site = Jekyll::Site.new(Jekyll.configuration({ "source" => dir, "destination" => File.join(dir, "_site"), "quiet" => true }.merge(config)))
      site.process
      return File.read(File.join(dir, "_site", "index.html"), :encoding => "UTF-8")
    end
  end

  def test_every_tool_in_every_language
    assert_equal 18, Widget.catalog.size
    Widget.catalog.each do |lang, locale|
      locale["tools"].each_key do |slug|
        widget = Widget.new(slug, { "lang" => lang, "credit" => "true" })
        assert_equal lang, widget.lang
        assert_includes widget.to_html, ">ArteonTools</a>"
      end
    end
  end

  def test_tag_in_page
    html = build("Text\n\n{% arteontool px-to-rem %}\n\n{% arteontool contrast-checker lang:de theme=\"dark\" color:'#1D4ED8' corners:square border:true height:500 credit:true %}\n\n**after**")
    assert_includes html, 'src="https://arteontools.com/embed/en/px-to-rem"'
    assert_includes html, "embed/de/contrast-checker?color=1d4ed8&amp;corners=square&amp;theme=dark"
    assert_includes html, "height:500px;border:1px solid #c9ccc2;border-radius:0"
    assert_includes html, "Dieses Tool stellt"
    assert_includes html, "<strong>after</strong>"
    refute_includes html, "&lt;iframe"
  end

  def test_page_language_variable_and_site_credit
    html = build("{% arteontool {{ page.tool }} %}", :front => "lang: ar\n", "arteontools" => { "credit" => true })
    assert_includes html, 'lang="ar" dir="rtl"'
    assert_includes html, "arteon-tools-widget-credit"
    assert_includes build("{% arteontool contrast-checker %}", "lang" => "nl"), "embed/en/contrast-checker"
    assert_includes build("{% arteontool px-to-rem %}", "lang" => "pl-PL"), "embed/pl/px-to-rem"
  end

  def test_mistakes
    ["", "nope", "../px-to-rem", "px-to-rem dark", "px-to-rem theme:neon", "px-to-rem colour:red", "px-to-rem lang:xx",
     "px-to-rem height:tall", "px-to-rem height:0", "px-to-rem height:99999", "px-to-rem border:yes",
     "px-to-rem color:'\"onload=x'", "px-to-rem theme:",].each do |markup|
      error = assert_raises(StandardError, markup) { build("{% arteontool #{markup} %}") }
      assert_match(/arteontool in index\.md/, error.message, markup)
    end
  end
end
