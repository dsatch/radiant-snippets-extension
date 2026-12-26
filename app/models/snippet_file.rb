# A snippet kept as a file with the site's code, app/templates/snippets/
# name.radius, rather than in the database. For developers: they aren't in
# the admin.
class SnippetFile < Struct.new(:name, :content)
  SUFFIX = ".radius".freeze

  class << self
    def find_by_name(name)
      new(name, File.read(path(name))) if path(name)
    end

    def root = Rails.root.join("app/templates/snippets").to_s

    # The snippet's file, if there is one. Only in the snippets folder and
    # the folders in it.
    def path(name)
      return if name.blank? || name.include?("\0")

      file = File.expand_path("#{name}#{SUFFIX}", root)
      file if file.start_with?("#{root}/") && File.file?(file)
    end
  end
end
