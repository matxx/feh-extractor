# frozen_string_literal: true

module FehExtractor
  module Readers
    module Stages
      class TerrainReader < IReader
        TYPE = [
          'Normal', 'Inside', 'Desert', 'Forest', '', 'River', 'Sea', 'Lava',
          'WallU', 'Wall1', 'Wall2', 'InsideWall1', 'InsideWall2', 'DesertWall1', 'DesertWall2',
          'Bridge', 'Defense', 'ForestDefense', 'DesertDefense', 'BridgeWall1', 'BridgeWall2',
          'Mountain', 'Trench', 'InsideTrench', 'DefenseTrench', 'InsideDefenseTrench', 'InsideWater',
          'AllyFortress', 'EnemyFortress', 'AllyCamp', 'EnemyCamp', 'RelayDefenseCamp', 'InsideRelayDefenseCamp',
          'AllyARStruct', 'EnemyARStruct', 'MSStruct', 'RBExit', 'InsideRBExit', 'DesertRBExit', 'ForestRBExit',
        ].freeze
        CATEGORY = %w[
          Normal Inside Desert Forest Sea Lava Bridge
          NormalDefense ForestDefense InsideDefense Sided River
        ].freeze

        def self.base_path = 'Common/SRPG/'

        # The other files of Common/SRPG/ have other formats.
        def self.file_pattern = 'Terrain'

        def parse
          nb = overview_long(0x08, 0x22252DA3A87C933C)
          read_array
          nb.times do
            prepare_object
            idx = get_int(0xDAE0A1AB)
            insert('index', idx)
            insert('_type', TYPE[idx])
            read_int('ally_break_index', 0x6FD07DD2, signed: true)
            read_int('enemy_break_index', 0x6FD07DD2, signed: true)
            read_byte('side', 0x21, signed: true)
            insert('category', CATEGORY[get_byte(0xCB)])
            read_bool('accessible', 0x17)
            read_byte('hp', 0xBA)
            read_bool('wall', 0xA8)
            read_bool('water', 0x7C)
            read_bool('bridge', 0x08)
            read_bool('trench', 0x30)
            read_bool('fortress', 0xDA)
            read_bool('sided', 0xCD)
            read_bool('exit', 0xE2)
            read_byte('damage_reduction', 0xAA)
            read_byte('heal', 0x7D)
            skip(0x07) # padding
            finish
          end
          finish
        end
      end
    end
  end
end
