# Finds a snippet by name: a snippet file first, then one in the database.
class SnippetFinder
  class << self
    def find_by_name(name)
      finder_types.each do |type|
        found = type.find_by_name(name)
        return found if found
      end
      nil
    end

    def finder_types
      [SnippetFile, Snippet]
    end
  end
end
