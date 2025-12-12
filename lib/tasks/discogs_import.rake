# lib/tasks/discogs_import.rake
namespace :discogs do
  desc "Importe les styles Discogs et la relation styles↔genres (pages=x, défaut 5)"
  task import_genres_styles: :environment do
    pages = (ENV["PAGES"] || 5).to_i
    DiscogsImportGenresStyles.new.call(pages: pages)
    puts "✅ Import terminé."
  end
end
