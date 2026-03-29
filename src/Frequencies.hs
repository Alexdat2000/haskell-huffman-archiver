module Frequencies
  ( byteFreqs
  ) where

import Data.ByteString (ByteString, unpack)
import Data.Array (Array, accumArray)
import Data.Word (Word8)

byteFreqs :: ByteString -> Array Int Int
byteFreqs = accumArray (+) 0 (0, 255) . map (\b -> (fromIntegral (b :: Word8), 1)) . unpack
