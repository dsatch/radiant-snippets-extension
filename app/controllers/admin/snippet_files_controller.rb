class Admin::SnippetFilesController < Admin::ResourceController
  require_role :designer, :admin,
    denied_url: { controller: "admin/pages", action: "index" },
    denied_message: "You must have designer privileges to perform this action."

  def show
    model
  end

  private

  def load_models
    self.models = SnippetFile.all
  end
end
