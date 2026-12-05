require 'spec_helper'

describe AgencyApiRepresentation do
  let(:agency) do
    Factory(:agency, name: 'Odd Agency').tap do |a|
      a.update_columns(slug: 'odd agency/é?x', logo_file_name: 'logo.JPEG', logo_updated_at: Time.utc(2011, 2, 3, 4, 5, 6))
    end
  end

  it "builds the agency page url the same way as the route helper" do
    expect(AgencyApiRepresentation.new(agency).value(:url)).to eq(AgencyApiRepresentation.agency_url(agency))
  end

  it "builds recent_articles_url the same way as the route helper" do
    expect(AgencyApiRepresentation.new(agency).value(:recent_articles_url)).to eq(
      AgencyApiRepresentation.api_v1_documents_url(:conditions => {:agency_ids => [agency.id]}, :order => "newest")
    )
  end

  it "returns the Paperclip logo urls" do
    expect(AgencyApiRepresentation.new(agency).value(:logo)).to eq(
      :thumb_url => agency.logo.url(:thumb),
      :small_url => agency.logo.url(:small),
      :medium_url => agency.logo.url(:medium),
    )
  end

  it "returns fresh logo urls when the logo changes" do
    AgencyApiRepresentation.new(agency).value(:logo)
    agency.update_columns(logo_file_name: 'new.gif', logo_updated_at: Time.utc(2024, 6, 7, 8, 9, 10))
    reloaded = Agency.find(agency.id)

    expect(AgencyApiRepresentation.new(reloaded).value(:logo)[:thumb_url]).to eq(reloaded.logo.url(:thumb))
    expect(AgencyApiRepresentation.new(reloaded).value(:logo)[:thumb_url]).to end_with("/#{agency.id}/thumb.gif?#{Time.utc(2024, 6, 7, 8, 9, 10).to_i}")
  end

  it "returns fresh logo urls when a logo with the same file name is replaced" do
    AgencyApiRepresentation.new(agency).value(:logo)
    agency.update_columns(logo_updated_at: Time.utc(2024, 6, 7, 8, 9, 10))
    reloaded = Agency.find(agency.id)

    expect(AgencyApiRepresentation.new(reloaded).value(:logo)).to eq(
      :thumb_url => reloaded.logo.url(:thumb),
      :small_url => reloaded.logo.url(:small),
      :medium_url => reloaded.logo.url(:medium),
    )
    expect(AgencyApiRepresentation.new(reloaded).value(:logo)[:thumb_url]).to end_with("?#{Time.utc(2024, 6, 7, 8, 9, 10).to_i}")
  end

  it "returns nil for an agency without a logo" do
    agency.update_columns(logo_file_name: nil, logo_updated_at: nil)

    expect(AgencyApiRepresentation.new(agency).value(:logo)).to be_nil
  end
end
