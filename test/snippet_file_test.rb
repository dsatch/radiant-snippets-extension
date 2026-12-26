require "test_helper"

class SnippetFileTest < ActionDispatch::IntegrationTest
  setup do
    @folder = Dir.mktmpdir
    @root = File.join(@folder, "snippets")
    FileUtils.mkdir_p(File.join(@root, "more"))
    { "snippets/banner.radius" => "<b><r:title /></b>", "snippets/v1.2.radius" => "dotted", "snippets/more/deep.radius" => "deep",
      "secret.radius" => "secret" }.each { |file, text| File.write(File.join(@folder, file), text) }
    root = @root
    SnippetFile.singleton_class.alias_method(:site_root, :root)
    SnippetFile.define_singleton_method(:root) { root }
  end

  teardown do
    SnippetFile.singleton_class.alias_method(:root, :site_root)
    FileUtils.remove_entry(@folder)
  end

  test "they're in the site's app/templates/snippets" do
    assert_equal Rails.root.join("app/templates/snippets").to_s, SnippetFile.site_root
  end

  test "r:snippet uses a file ahead of the database's snippet" do
    Snippet.create!(name: "banner", content: "database")
    Snippet.create!(name: "other", content: "database")
    home = page("Home")
    assert_equal "<b>Home</b>", render_tags(home, '<r:snippet name="banner" />')
    assert_equal "database", render_tags(home, '<r:snippet name="other" />')
    assert_equal "deep", render_tags(home, '<r:snippet name="more/deep" />')
  end

  test "only files in the snippets folder" do
    ["../secret", "more/../../secret", File.join(@folder, "secret"), "", "a\0b"].each { assert_nil SnippetFile.find_by_name(_1), _1.inspect }
  end

  test "a changed file is used straight away" do
    assert_equal "dotted", SnippetFile.find_by_name("v1.2").content
    File.write(File.join(@root, "v1.2.radius"), "changed")
    assert_equal "changed", SnippetFile.find_by_name("v1.2").content
  end

  test "they aren't in the admin" do
    admin_sign_in
    get "/admin/snippets"
    assert_select "a[href='/admin/snippet_files']", 0
    assert_empty Rails.application.routes.named_routes.names.grep(/snippet_file/)
  end
end
