require "test_helper"

class GenerationLimiterTest < ActiveSupport::TestCase
  self.fixture_table_names = []

  setup do
    Rails.cache.clear
  end

  test "allows five generations" do
    limiter = GenerationLimiter.new(ip: "203.0.113.10", limit: 5)

    5.times do |i|
      assert_equal i + 1, limiter.check!
    end
  end

  test "blocks the sixth generation" do
    limiter = GenerationLimiter.new(ip: "203.0.113.10", limit: 5)

    5.times { limiter.check! }

    assert_raises(GenerationLimiter::LimitExceeded) do
      limiter.check!
    end
  end

  test "uses a separate counter for each IP" do
    first_ip = GenerationLimiter.new(ip: "203.0.113.10", limit: 1)
    second_ip = GenerationLimiter.new(ip: "203.0.113.11", limit: 1)

    first_ip.check!
    assert_equal 1, second_ip.check!
  end

  test "resets the counter after 24 hours" do
    limiter = GenerationLimiter.new(ip: "203.0.113.10", limit: 5)

    assert_equal 1, limiter.check!

    travel 24.hours + 1.second do
      assert_equal 1, limiter.check!
    end
  end
end
