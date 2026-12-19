# frozen_string_literal: true

require 'feh/bin'

module FehExtractor
  module Tool
    # Decrypt and decompress FeH `.bin.lz` files with the `feh-bin` gem.
    #
    # Two formats exist: XOR-encrypted LZ11 archives (header byte `0x17`)
    # and XOR-encrypted uncompressed data (header byte `0x04`).
    module Decompresser
      # The buffer is not a valid `.bin.lz` file.
      class InvalidFormatError < StandardError; end

      LZ11_HEADER = 0x17
      PLAIN_HEADER = 0x04

      module_function

      # Return the decompressed data as a binary String.
      def decompress(buffer)
        bytes = buffer.is_a?(String) ? buffer.bytes : buffer.to_a
        return ''.b if bytes.empty?

        result = bytes.first == PLAIN_HEADER ? Feh::Bin.read_bin_lz04(bytes) : Feh::Bin.decompress(bytes)
        raise InvalidFormatError, result.to_s if result.is_a?(Symbol)

        result.pack('C*')
      end
    end
  end
end
