# A snippet kept as a file with the site's code, app/templates/snippets/
# name.radius, rather than in the database. Admins can see them but not
# change them.
class SnippetFile < Struct.new(:name, :content)
  SUFFIX = ".radius".freeze

  class << self
    def find_by_name(name)
      new(name, File.read(path(name))) if path(name)
    end

    def find(name)
      find_by_name(name) || raise(ActiveRecord::RecordNotFound, "Couldn't find the snippet file #{name}")
    end

    def all
      Dir.glob(File.join(root, "*#{SUFFIX}")).sort.map { |file| find(File.basename(file, SUFFIX)) }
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

  def to_param = name

  def updated_at = File.mtime(self.class.path(name))
end
