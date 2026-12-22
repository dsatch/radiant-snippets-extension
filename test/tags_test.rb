require "test_helper"

class SnippetMarkdownFilter < TextFilter
  def filter(text) = "#{text} for Snippets!"
end

# The old extension's page_spec.
class TagsTest < ActiveSupport::TestCase
  SNIPPETS = {
    "first" => "test", "radius" => "<r:title />",
    "global_page_cascade" => "<r:children:each><r:page:title /> </r:children:each>",
    "recursive" => "<r:children:each><r:snippet name='recursive' /></r:children:each><r:title />",
    "yielding" => "Before...<r:yield/>...and after", "div_wrap" => "<div><r:yield/></div>",
    "nested_yields" => '<snippet name="div_wrap">above <r:yield/> below</snippet>',
    "yielding_often" => "<r:yield/> is <r:yield/>er than <r:yield/>"
  }.freeze

  setup do
    SNIPPETS.each { |name, content| Snippet.create!(name: name, content: content) }
    Snippet.create!(name: "markdown", content: "**markdown**", filter_id: "Snippet Markdown")
    @home = page("Home", body: "home")
    @parent = page("Parent", parent: @home)
    @child = page("Child", parent: @parent)
    page("Second child", parent: @parent)
    page("Grandchild", parent: @child)
  end

  def shows(expected, text, on: @home) = assert_equal(expected, render_tags(on, text))

  test "a snippet, with its filter and its tags" do
    shows "test", '<r:snippet name="first" />'
    shows "test", '<r:snippet name=" first " />'
    shows "test", '<r:snippet name="first"></r:snippet>'
    shows "**markdown** for Snippets!", '<r:page><r:snippet name="markdown" /></r:page>'
    shows "Home", '<r:snippet name="radius" />'
  end

  test "the page stays the page being shown, in a snippet and in one inside itself" do
    shows "Parent Parent ", '<r:snippet name="global_page_cascade" />', on: @parent
    shows "GrandchildChild", '<r:snippet name="recursive" />', on: @child
  end

  test "r:yield puts in what's between the snippet's tags" do
    shows "Before...inner...and after", '<r:snippet name="yielding">inner</r:snippet>'
    shows "test", '<r:snippet name="first">content disappears!</r:snippet>'
    shows "<div>Before...Hello, World!...and after</div>",
          '<r:snippet name="div_wrap"><r:snippet name="yielding">Hello, World!</r:snippet></r:snippet>'
    shows '<snippet name="div_wrap">above the content below</snippet>', '<r:snippet name="nested_yields">the content</r:snippet>'
    shows "French is Frencher than French", '<r:snippet name="yielding_often">French</r:snippet>'
    shows "", "<r:yield/>"
  end

  test "a snippet that isn't there, or has no name" do
    error = assert_raises(SnippetTags::TagError) { render_tags(@home, '<r:snippet name="non-existent" />') }
    assert_equal "snippet 'non-existent' not found", error.message
    error = assert_raises(StandardTags::TagError) { render_tags(@home, "<r:snippet />") }
    assert_equal "`snippet' tag must contain a `name' attribute.", error.message
  end

  test "the tags are in Radiant's list of tags" do
    assert_match(/Renders the snippet specified/, Page.tag_descriptions["snippet"])
    assert Page.tag_descriptions["yield"]
  end
end
