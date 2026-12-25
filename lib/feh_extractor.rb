# frozen_string_literal: true

require 'fileutils'
require 'json'
require 'time'
require 'zeitwerk'
require 'dotenv'
require 'active_support'
require 'active_support/core_ext/class/subclasses'
require 'active_support/core_ext/string/inflections'

# Extract the data of Fire Emblem Heroes from its game files.
module FehExtractor
  # File names whose constant is not the default camelization.
  INFLECTIONS = {
    'ho_bgm_reader' => 'HOBGMReader',
    'map_bgm_reader' => 'MapBGMReader',
  }.freeze

  def self.loader
    @loader ||= Zeitwerk::Loader.for_gem.tap do |loader|
      loader.inflector.inflect(INFLECTIONS)
    end
  end
end

# the variables already set in the environment win over the `.env` file
Dotenv.load(File.expand_path('../.env', __dir__))
FehExtractor.loader.setup
