{-# LANGUAGE ScopedTypeVariables #-}
module Tests
  ( tests
  ) where

import Test.Tasty
import Test.Tasty.HUnit
import Data.ByteString (ByteString)
import Data.ByteString qualified as ByteString
import Data.Array (Array, (!), accumArray, elems)
import Data.Maybe (fromMaybe)
import Data.Word (Word8)
import System.FilePath ((</>))
import System.IO.Temp (withSystemTempDirectory)

import Format (decodeHeader, encodeHeader)
import Compress (compress)
import Decompress (decode, decompress)
import Frequencies (byteFreqs)
import HuffmanTree (HuffmanTrieNode (..), buildHuffmanTrieNode, buildCodeTable)

tests :: TestTree
tests =
  testGroup
    "archiver"
    [ huffmanTreeTests,
      frequenciesTests,
      archiveTests,
      buildCodeTableTests,
      decodeTests,
      endToEndTests
    ]


assertNode :: Maybe HuffmanTrieNode -> IO (Int, Word8, HuffmanTrieNode, HuffmanTrieNode)
assertNode (Just (Node f m l r)) = return (f, m, l, r)
assertNode _ = assertFailure "expected Node" >> undefined

assertLeaf :: Maybe HuffmanTrieNode -> IO (Int, Word8)
assertLeaf (Just (Leaf f s)) = return (f, s)
assertLeaf _ = assertFailure "expected Leaf" >> undefined


huffmanTreeTests :: TestTree
huffmanTreeTests =
  testGroup
    "HuffmanTree"
    [ testCase "empty input" $
        buildHuffmanTrieNode [] @?= Nothing,
      testCase "all-zero frequencies" $
        buildHuffmanTrieNode [(0, 0), (1, 0)] @?= Nothing,
      testCase "single symbol" $ do
        (f, s) <- assertLeaf (buildHuffmanTrieNode [(42, 7)])
        f @?= 7
        s @?= 42,
      testCase "two symbols" $ do
        (f, _, _, _) <- assertNode (buildHuffmanTrieNode [(0, 3), (1, 5)])
        f @?= 8,
      testCase "lower frequency" $ do
        (_, _, l, _) <- assertNode (buildHuffmanTrieNode [(0, 1), (1, 10)])
        case l of
          Leaf f _     -> f @?= 1
          _        -> assertFailure "expected Leaf",
      testCase "tiebreaker" $ do
        (_, _, l, _) <- assertNode (buildHuffmanTrieNode [(5, 2), (3, 2)])
        case l of
          Leaf _ s -> s @?= 3
          _        -> assertFailure "expected Leaf",
      testCase "minSymbol" $ do
        (_, m, _, _) <- assertNode (buildHuffmanTrieNode [(10, 1), (20, 1), (5, 2)])
        m @?= 5
    ]


frequenciesTests :: TestTree
frequenciesTests =
  testGroup
    "Frequencies"
    [ testCase "empty input" $
        elems (byteFreqs ByteString.empty) @?= replicate 256 0,
      testCase "single byte" $ do
        let arr = byteFreqs (ByteString.singleton 65)
        arr ! 65 @?= 1
        sum (elems arr) @?= 1,
      testCase "repeated bytes" $ do
        let arr = byteFreqs (ByteString.replicate 100 0)
        arr ! 0 @?= 100
        sum (elems arr) @?= 100
    ]


emptyFreqArr :: Array Int Int
emptyFreqArr = accumArray (+) 0 (0, 255) []

archiveTests :: TestTree
archiveTests =
  testGroup
    "Format"
    [ testCase "encodeHeader length" $
        ByteString.length (encodeHeader 0 emptyFreqArr) @?= 1028,
      testCase "decodeHeader size" $ do
        let arr :: Array Int Int
            arr     = accumArray (+) 0 (0, 255) [(65, 3), (66, 7)]
            bs      = encodeHeader 100 arr `ByteString.append` ByteString.singleton 0
            (sz, _) = decodeHeader bs
        sz @?= 100,
      testCase "decodeHeader frequencies" $ do
        let arr :: Array Int Int
            arr     = accumArray (+) 0 (0, 255) [(65, 3), (66, 7)]
            bs      = encodeHeader 0 arr `ByteString.append` ByteString.singleton 0
            (_, fs) = decodeHeader bs
            freqOf b = fromMaybe 0 (lookup b fs)
        freqOf 65 @?= 3
        freqOf 66 @?= 7
        freqOf 67 @?= 0
    ]


buildCodeTableTests :: TestTree
buildCodeTableTests =
  testGroup
    "buildCodeTable"
    [ testCase "single-leaf tree" $
        buildCodeTable (Leaf 5 65) ! 65 @?= [False],
      testCase "single-leaf tree" $
        all null [buildCodeTable (Leaf 5 65) ! i | i <- [0 .. 255], i /= 65] @?= True,
      testCase "two-symbol tree" $ do
        case buildHuffmanTrieNode [(65, 1), (66, 2)] of
          Nothing   -> assertFailure "expected tree"
          Just tree -> do
            length (buildCodeTable tree ! 65) @?= 1
            length (buildCodeTable tree ! 66) @?= 1,
      testCase "two-symbol codes" $
        case buildHuffmanTrieNode [(65, 1), (66, 2)] of
          Nothing   -> assertFailure "expected tree"
          Just tree ->
            let t = buildCodeTable tree
            in (t ! 65 /= t ! 66) @?= True
    ]


decodeTests :: TestTree
decodeTests =
  testGroup
    "decode"
    [ testCase "single-leaf tree" $
        decode (Leaf 7 99) 5 ByteString.empty @?= replicate 5 99,
      testCase "empty output" $
        case buildHuffmanTrieNode [(0, 3), (1, 5)] of
          Nothing   -> assertFailure "expected tree"
          Just tree -> decode tree 0 ByteString.empty @?= []
    ]


e2e :: String -> ByteString -> TestTree
e2e name input =
  testCase name $
    withSystemTempDirectory "huffman-e2e" $ \dir -> do
      let src = dir </> "input"
          arc = dir </> "archive"
          dst = dir </> "output"
      ByteString.writeFile src input
      compress src arc
      decompress arc dst
      result <- ByteString.readFile dst
      result @?= input

endToEndTests :: TestTree
endToEndTests =
  testGroup
    "End-to-end"
    [ e2e "empty file"           ByteString.empty,
      e2e "single byte"          (ByteString.singleton 0xAB),
      e2e "1000 bytes" (ByteString.replicate 1000 0x42),
      e2e "all values"  (ByteString.pack [0 .. 255]),
      e2e "all values repeating" (ByteString.pack (concat (replicate 100 [0 .. 255])))
    ]
