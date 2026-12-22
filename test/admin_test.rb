require "test_helper"

class SnippetReferenceFilter < TextFilter
  description "How to use it"
end

# The old extension's features and controller spec.
class AdminTest < ActionDispatch::IntegrationTest
  setup { @first = Snippet.create!(name: "first", content: "test") }

  test "the list, and the menu under Design" do
    admin_sign_in("designer", designer: true)
    get "/admin/snippets"
    assert_response :success
    assert_select "#snippets td.name a[href=?]", "http://www.example.com/admin/snippets/#{@first.id}/edit", text: "first"
    assert_select "a[href='/admin/snippets']", text: "Snippets"
    assert_select "a[href='/admin/snippet_files']", text: "Snippet Files"
    assert_no_match(/translation[ _]missing/i, response.body)
  end

  test "an empty list" do
    @first.destroy
    admin_sign_in
    get "/admin/snippets"
    assert_select "td.empty[colspan='2']", text: "No Snippets"
  end

  test "making one, carrying on editing, and changing it" do
    admin_sign_in
    get "/admin/snippets/new"
    assert_select "h1", text: "New Snippet"
    assert_select "input[type=submit][value='Create Snippet']"
    assert_select "[data-controller=reference] select#part_snippet_filter_id option", text: "Snippet Reference"
    assert_select "a[data-action='reference#loadFilter'][data-part-slug=snippet]"
    assert_select "label[for=snippet_content]", text: "Body"
    assert_no_match(/translation[ _]missing/i, response.body)
    post "/admin/snippets", params: { snippet: { name: "mine", content: "My snippet", filter_id: "" }, continue: "x" }
    mine = Snippet.find_by!(name: "mine")
    assert_redirected_to "/admin/snippets/#{mine.id}/edit"
    follow_redirect!
    assert_select "h1", text: "Edit Snippet"
    assert_select "textarea", text: "My snippet"
    assert_select "p.updated_line", text: /Admin/
    patch "/admin/snippets/#{mine.id}", params: { snippet: { content: "Changed", lock_version: 0 } }
    assert_redirected_to "/admin/snippets"
    assert_equal ["Changed", "Admin"], [mine.reload.content, mine.updated_by.name]
  end

  test "a mistake shows the form again, and so does someone else's change" do
    admin_sign_in
    post "/admin/snippets", params: { snippet: { name: "", content: "My snippet" } }
    assert_response :unprocessable_entity
    assert_select "textarea", text: "My snippet"
    @first.update!(content: "theirs")
    patch "/admin/snippets/#{@first.id}", params: { snippet: { content: "mine", lock_version: 0 } }
    assert_response :conflict
    assert_equal "theirs", @first.reload.content
  end

  test "removing one, once asked" do
    admin_sign_in
    get "/admin/snippets/#{@first.id}/remove"
    assert_select "strong.warning", text: "permanently remove"
    assert_select ".title", text: "first"
    assert_select "input[type=submit][value='Delete Snippet']"
    delete "/admin/snippets/#{@first.id}"
    assert_redirected_to "/admin/snippets"
    assert_empty Snippet.all
  end

  test "one that isn't there" do
    admin_sign_in
    [[:get, "/edit"], [:get, "/remove"], [:patch, ""], [:delete, ""]].each do |method, rest|
      send(method, "/admin/snippets/999#{rest}")
      assert_redirected_to "/admin/snippets"
      assert_equal "Snippet could not be found.", flash[:notice]
    end
  end

  test "as JSON, and at its own address" do
    admin_sign_in
    get "/admin/snippets/#{@first.id}.json"
    assert_equal "test", response.parsed_body["content"]
    get "/admin/snippets.json"
    assert_equal ["first"], response.parsed_body.map { _1["name"] }
    get "/admin/snippets/#{@first.id}"
    assert_redirected_to "/admin/snippets/#{@first.id}/edit"
  end

  test "a long list has pages" do
    50.times { Snippet.create!(name: format("snippet_%02d", _1 + 1)) }
    admin_sign_in
    get "/admin/snippets"
    assert_select ".pagination"
    assert_select "#snippets td.name", 50
    get "/admin/snippets?p=2"
    assert_select "#snippets td.name", text: "snippet_50"
    get "/admin/snippets?pp=all"
    assert_select "#snippets td.name", 51
  end

  test "only designers and admins" do
    get "/admin/snippets"
    assert_redirected_to "/admin/login"
    admin_sign_in("writer", admin: false)
    get "/admin/pages"
    assert_select "a[href='/admin/snippets']", 0
    [[:get, "/admin/snippets"], [:get, "/admin/snippets/new"], [:post, "/admin/snippets"], [:get, "/admin/snippets/#{@first.id}/edit"],
     [:patch, "/admin/snippets/#{@first.id}"], [:delete, "/admin/snippets/#{@first.id}"]].each do |method, path|
      send(method, path, params: { snippet: { name: "x" } })
      assert_redirected_to "/admin/pages"
      assert_equal "You must have designer privileges to perform this action.", flash[:error]
    end
    assert_equal ["first"], Snippet.pluck(:name)
  end

  test "the settings page has the filter new snippets start with" do
    admin_sign_in
    get "/admin/configuration/edit"
    assert_select "select[name='config[defaults.snippet.filter]'] option", text: "Snippet Reference"
  end

  test "the regions are the old ones" do
    admin = Radiant::AdminUI.instance
    assert_equal admin.snippet, admin.snippets
    assert_equal %w[edit_title edit_content edit_filter], admin.snippet.edit.form.to_a
    assert_equal %w[edit_buttons edit_timestamp], admin.snippet.new.form_bottom.to_a
    assert_equal %w[title_cell actions_cell], admin.snippet.index.tbody.to_a
  end
end
