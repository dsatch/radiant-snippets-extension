require "radiant/extension"

module RadiantSnippets
  # The snippets extension as a Radiant extension (Rails engine): reusable
  # bits of content, edited under Design and put on pages, layouts and other
  # snippets with r:snippet. Its classes keep their old names, beside
  # Radiant's own Layout and Admin::LayoutsController.
  class Engine < Rails::Engine
    include Radiant::Extension

    extension_name "Snippets"
    description    "Reusable bits of content for pages and layouts."
    version        RadiantSnippets::VERSION
    url            "https://github.com/dsatch/radiant-snippets-extension"

    nav "Design" do |tab|
      tab.add_item "Snippets", "/admin/snippets"
      tab.add_item "Snippet Files", "/admin/snippet_files"
    end

    # Ahead of Radiant's own, whose last route takes every address.
    initializer "radiant_snippets.routes" do |app|
      app.routes.prepend do
        namespace :admin do
          resources(:snippets) { get :remove, on: :member }
          # A file's name can have a dot in it.
          resources :snippet_files, only: %i[index show], constraints: { id: %r{[^/]+} }, format: false
        end
      end
    end

    config.to_prepare do
      ::Page.include(SnippetTags) unless ::Page < SnippetTags
      RadiantSnippets::Engine.add_admin_regions
      RadiantSnippets::Engine.define_filter_setting
    end

    # admin.snippet and admin.snippet_file, for other extensions to add to.
    def self.add_admin_regions(admin = ::Radiant::AdminUI.instance)
      %w[snippet snippet_file].each do |set|
        next if admin.respond_to?(set)

        admin.class.class_eval do
          attr_accessor set
          alias_method "#{set}s", set
        end
      end
      admin.snippet      ||= snippet_regions
      admin.snippet_file ||= snippet_file_regions
    end

    def self.snippet_regions
      edit = region_set(main: %w[edit_header edit_form], form: %w[edit_title edit_content edit_filter],
                        form_bottom: %w[edit_buttons edit_timestamp])
      OpenStruct.new(edit: edit, new: edit,
                     index: region_set(top: [], thead: %w[title_header actions_header], tbody: %w[title_cell actions_cell],
                                       bottom: %w[new_button]))
    end

    def self.snippet_file_regions
      OpenStruct.new(show: region_set(main: %w[header], display_content: %w[title content], bottom: %w[timestamp]),
                     index: region_set(top: [], thead: %w[title_header], tbody: %w[title_cell], bottom: []))
    end

    def self.region_set(regions)
      ::Radiant::AdminUI::RegionSet.new { |set| regions.each { |name, parts| set.public_send(name).concat(parts) } }
    end

    # The filter new snippets start with: Radiant's settings page lists it,
    # and this gives it a select box.
    def self.define_filter_setting(definitions = ::Radiant::Config.definitions)
      key = "defaults.snippet.filter"
      return unless definitions[key].nil? || definitions[key].empty?

      definitions[key] = ::Radiant::Config::Definition.new(select_from: -> { TextFilter.descendants_names }, allow_blank: true)
    end
  end
end
