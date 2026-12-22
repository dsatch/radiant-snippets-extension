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

  test "designers see them in the admin" do
    admin_sign_in("designer", designer: true)
    get "/admin/snippet_files"
    assert_equal %w[banner v1.2], css_select("#snippet_files td.name a").map { _1.text.strip }
    get "/admin/snippet_files/v1.2"
    assert_response :success
    assert_select "textarea[readonly]", text: "dotted"
    get "/admin/snippet_files/nothing"
    assert_redirected_to "/admin/snippet_files"
    get "/admin/snippet_files/..%2Fsecret"
    assert_no_match "secret</textarea>", response.body
  end

  test "and nobody else" do
    admin_sign_in("writer", admin: false)
    get "/admin/snippet_files"
    assert_redirected_to "/admin/pages"
  end
end
