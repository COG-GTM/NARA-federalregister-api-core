class AgencyApiRepresentation < ApiRepresentation
  LOGO_URL_CACHE_LIMIT = 5_000

  class << self
    # Route generation and Paperclip URL interpolation dominate the cost of
    # rendering the full agency list; the URL prefixes depend only on the
    # process-wide default_url_options and logo URLs only on the cache key.
    def agency_page_url(agency)
      slug = agency.to_param
      return agency_url(agency) if slug.blank?

      @agency_url_prefix ||= "#{agencies_url}/".freeze
      @agency_url_prefix + ActionDispatch::Journey::Router::Utils.escape_segment(slug)
    end

    def recent_articles_url(agency)
      @recent_articles_url_prefix ||= "#{api_v1_documents_url}?".freeze
      @recent_articles_url_prefix + {:conditions => {:agency_ids => [agency.id]}, :order => "newest"}.to_query
    end

    def logo_urls(agency)
      cache = (@logo_url_cache ||= Concurrent::Map.new)
      cache.clear if cache.size > LOGO_URL_CACHE_LIMIT

      cache.compute_if_absent([agency.id, agency.logo_file_name, agency.logo_updated_at]) do
        logo = agency.logo
        {
          :thumb_url => logo.url(:thumb).freeze,
          :small_url => logo.url(:small).freeze,
          :medium_url => logo.url(:medium).freeze,
        }.freeze
      end.dup
    end
  end

  field(:id)
  field(:parent_id)
  field(:child_ids){|agency| agency.children.map(&:id) || []}
  field(:child_slugs){|agency| agency.children.map(&:slug) || []}
  field(:name)
  field(:short_name) {|agency| agency.short_name.blank? ? nil : agency.short_name}
  field(:slug)
  field(:url, :select => :slug) {|agency| agency_page_url(agency)}
  field(:agency_url, :select => :url) {|agency| agency.url}
  field(:description)
  field(:recent_articles_url, :select => :id) {|agency| recent_articles_url(agency)}
  field(:logo, :select => [:logo_file_name, :logo_updated_at]) do |agency|
    logo_urls(agency) if agency.logo_file_name.present?
  end
end
