RSpec.describe PgpoolNoLoadBalance do
  it "has a version number" do
    expect(PgpoolNoLoadBalance::VERSION).not_to be nil
  end

  describe ".force" do
    it "forces the primary inside the block" do
      PgpoolNoLoadBalance.force do
        expect(PgpoolNoLoadBalance.force?).to be(true)
      end
    end

    it "stops forcing the primary after the block" do
      PgpoolNoLoadBalance.force { nil }

      expect(PgpoolNoLoadBalance.force?).to be(false)
    end

    it "stops forcing the primary when the block raises" do
      expect { PgpoolNoLoadBalance.force { raise "boom" } }.to raise_error("boom")

      expect(PgpoolNoLoadBalance.force?).to be(false)
    end

    it "keeps forcing the primary in the outer block after a nested call" do
      PgpoolNoLoadBalance.force do
        PgpoolNoLoadBalance.force { nil }

        expect(PgpoolNoLoadBalance.force?).to be(true)
      end

      expect(PgpoolNoLoadBalance.force?).to be(false)
    end
  end
end
