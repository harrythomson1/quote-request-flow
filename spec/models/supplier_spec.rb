require "rails_helper"

RSpec.describe Supplier, type: :model do
  it "has a valid factory" do
    expect(build(:supplier)).to be_valid
  end

  it "requires a name" do
    expect(build(:supplier, name: nil)).not_to be_valid
  end

  it "requires a unique name, case-insensitively" do
    create(:supplier, name: "Travis Perkins")
    expect(build(:supplier, name: "travis perkins")).not_to be_valid
  end
end
