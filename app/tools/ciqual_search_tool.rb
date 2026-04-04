class CiqualSearchTool < RubyLLM::Tool
  description "Recherche un aliment dans la base CIQUAL (base officielle française de " \
              "composition nutritionnelle des aliments) et retourne ses données nutritionnelles " \
              "pour 100g. Utilise le nom français de l'aliment pour la recherche."

  param :query, desc: "Nom de l'aliment en français (ex: 'banane', 'riz basmati cuit', 'poulet rôti')"

  CIQUAL_URL = "https://ciqual.anses.fr/esearch/aliments/_search"

  def execute(query:)
    response = Faraday.post(CIQUAL_URL) do |req|
      req.headers["Content-Type"] = "application/json"
      req.headers["Accept"] = "application/json"
      req.headers["Origin"] = "https://ciqual.anses.fr"
      req.headers["Referer"] = "https://ciqual.anses.fr/"
      req.body = {
        from: 0,
        size: 5,
        query: {
          match: {
            nomIndexFr: { query: query, fuzziness: "AUTO" }
          }
        },
        sort: "_score"
      }.to_json
    end

    data = JSON.parse(response.body)
    hits = data.dig("hits", "hits") || []

    return { error: "Aucun aliment trouvé pour '#{query}'" } if hits.empty?

    hits.map do |hit|
      source = hit["_source"]
      {
        name: source["nomFr"],
        nutrients: extract_nutrients(source["compos"])
      }
    end
  rescue Faraday::Error => e
    { error: "Erreur CIQUAL: #{e.message}" }
  end

  private

  def extract_nutrients(compos)
    return {} unless compos

    nutrients = {}
    compos.each do |c|
      key = c["constNomEng"]
      value = c["compoTeneur"]
      nutrients[key] = value
    end
    nutrients
  end
end
