require "rails_helper"

RSpec.describe Material, type: :model do
  it "has a valid factory" do
    expect(build(:material)).to be_valid
  end

  it "requires a name" do
    expect(build(:material, name: nil)).not_to be_valid
  end

  it "requires a unit" do
    expect(build(:material, unit: nil)).not_to be_valid
  end

  it "requires a unique name, case-insensitively" do
    create(:material, name: "Concrete blocks")
    expect(build(:material, name: "concrete blocks")).not_to be_valid
  end
end
