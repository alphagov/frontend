class MiniSite < ContentItem
  include EmphasisedOrganisations
  include NationalApplicability

  def featured_items
    (details["ordered_featured_documents"] || []).map do |i|
      {
        description: i["summary"],
        heading_text: i["title"],
        href: i["href"],
        image_alt: i["image"]["alt_text"],
        image_src: i["image"]["url"],
      }
    end
  end

  def header_image
    return unless details["images"]

    details["images"].select { |i| i["type"] == "header" }.first&.deep_symbolize_keys
  end

  def logo_image
    return unless details["images"]

    details["images"].select { |i| i["type"] == "logo" }.first&.deep_symbolize_keys
  end

  def ordered_navigation_items
    ordered_navigation_items_list.map { |item|
      navigation_items.find { it.content_id == item["content_id"] }
    }.compact
  end

  def root_navigation_item
    navigation_items.find { it.document_type == "mini_site_landing" }
  end

private

  def ordered_navigation_items_list
    shared_navigations = linked("shared_navigations") || []
    return [] unless shared_navigations.any?

    shared_navigations.first.content_store_response.dig("details", "ordered_navigation_items") || []
  end

  def navigation_items
    shared_navigations = linked("shared_navigations") || []
    return [] unless shared_navigations.any?

    navigation_items_array = shared_navigations.first.content_store_response["links"]["navigation_items"]
    return [] unless navigation_items_array.any?

    navigation_items_array.map { |navigation_items_hash| ContentItemFactory.build(navigation_items_hash) }
  end
end
