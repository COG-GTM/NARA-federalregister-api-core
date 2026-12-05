require 'spec_helper'

describe AgencyApiRepresentation do
  def value(field, agency)
    AgencyApiRepresentation.new(agency).value(field)
  end

  let(:agency) do
    Factory(:agency, name: 'Odd Agency').tap do |a|
      a.update_columns(slug: 'odd agency/é?x', logo_file_name: 'logo.JPEG', logo_updated_at: Time.utc(2011, 2, 3, 4, 5, 6))
    end
  end

  it "builds the agency page url the same way as the route helper" do
    expect(value(:url, agency)).to eq(AgencyApiRepresentation.agency_url(agency))
  end

  it "builds recent_articles_url the same way as the route helper" do
    expect(value(:recent_articles_url, agency)).to eq(
      AgencyApiRepresentation.api_v1_documents_url(:conditions => {:agency_ids => [agency.id]}, :order => "newest")
    )
  end

  it "returns the Paperclip logo urls" do
    expect(value(:logo, agency)).to eq(
      :thumb_url => agency.logo.url(:thumb),
      :small_url => agency.logo.url(:small),
      :medium_url => agency.logo.url(:medium),
    )
  end

  it "returns fresh logo urls when the logo changes" do
    value(:logo, agency)
    agency.update_columns(logo_file_name: 'new.gif', logo_updated_at: Time.utc(2024, 6, 7, 8, 9, 10))
    reloaded = Agency.find(agency.id)

    expect(value(:logo, reloaded)[:thumb_url]).to eq(reloaded.logo.url(:thumb))
    expect(value(:logo, reloaded)[:thumb_url]).to end_with("/#{agency.id}/thumb.gif?#{Time.utc(2024, 6, 7, 8, 9, 10).to_i}")
  end

  it "returns fresh logo urls when a logo with the same file name is replaced" do
    value(:logo, agency)
    agency.update_columns(logo_updated_at: Time.utc(2024, 6, 7, 8, 9, 10))
    reloaded = Agency.find(agency.id)

    expect(value(:logo, reloaded)).to eq(
      :thumb_url => reloaded.logo.url(:thumb),
      :small_url => reloaded.logo.url(:small),
      :medium_url => reloaded.logo.url(:medium),
    )
    expect(value(:logo, reloaded)[:thumb_url]).to end_with("?#{Time.utc(2024, 6, 7, 8, 9, 10).to_i}")
  end

  it "returns nil for an agency without a logo" do
    agency.update_columns(logo_file_name: nil, logo_updated_at: nil)

    expect(value(:logo, agency)).to be_nil
  end
end
