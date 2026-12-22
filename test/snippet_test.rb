require "test_helper"

class SnippetTest < ActiveSupport::TestCase
  test "a name is needed, once only, without spaces and up to 100 characters" do
    Snippet.create!(name: "first")
    ["", " ", nil, "first", "has space", "has\ttab", "two\nlines", "x" * 101].each { assert_not Snippet.new(name: _1).valid?, _1.inspect }
    ["abc", "abcd-efg", "abcd_efg", "abc.html", "/", "123", "x" * 100].each { assert Snippet.new(name: _1).valid?, _1 }
    assert_not Snippet.new(name: "filter", filter_id: "x" * 26).valid?
  end

  test "a new snippet gets the default filter, and an old one keeps its own" do
    old = Snippet.create!(name: "old")
    Radiant::Config.definitions.delete("defaults.snippet.filter")
    Radiant::Config["defaults.snippet.filter"] = "Textile"
    assert_equal "Textile", Snippet.new.filter_id
    assert_nil Snippet.find(old.id).filter_id
  ensure
    RadiantSnippets::Engine.define_filter_setting
  end

  test "who made and changed it is kept" do
    user = User.create!(name: "Kiri", login: "kiri", password: "Rimu-2026", password_confirmation: "Rimu-2026")
    UserActionObserver.current_user = user
    snippet = Snippet.create!(name: "first")
    assert_equal user, snippet.created_by
    snippet.update!(content: "new")
    assert_equal user, snippet.updated_by
  ensure
    UserActionObserver.current_user = nil
  end

  test "the migration leaves a site's snippets alone, and makes the table when there's none" do
    Snippet.create!(name: "kept", content: "kept")
    load RadiantSnippets::Engine.root.join("db/migrate/20261223000001_create_snippets.rb")
    CreateSnippets.new.up
    assert_equal "kept", Snippet.find_by(name: "kept").content
    was = Snippet.columns_hash.transform_values(&:sql_type)
    Snippet.connection.drop_table(:snippets)
    CreateSnippets.new.up
    Snippet.reset_column_information
    assert_equal was.sort, Snippet.columns_hash.transform_values(&:sql_type).sort
  end
end
