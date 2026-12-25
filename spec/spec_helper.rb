# frozen_string_literal: true

require 'stringio'
require_relative '../lib/feh_extractor'

FehExtractor.loader.eager_load

RSpec.configure do |config|
  config.expect_with :rspec do |expectations|
    expectations.include_chain_clauses_in_custom_matcher_descriptions = true
  end
  config.mock_with :rspec do |mocks|
    mocks.verify_partial_doubles = true
  end
  config.shared_context_metadata_behavior = :apply_to_host_groups
  config.disable_monkey_patching!
  config.order = :random
  Kernel.srand config.seed

  # Specs tagged `:assets` read the game files: skip them when they are not available.
  unless ENV.key?('FEH_ASSETS_ROOT') && File.directory?(FehExtractor::Config.assets_dir)
    config.filter_run_excluding(:assets)
  end
end
