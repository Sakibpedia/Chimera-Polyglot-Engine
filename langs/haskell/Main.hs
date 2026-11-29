module Main where
import Data.Char (chr, ord, toUpper, toLower, isSpace)
import Data.List (sort, intercalate)

rot13 :: String -> String
rot13 = map f where
  f c | c >= 'A' && c <= 'Z' = chr (ord 'A' + (ord c - ord 'A' + 13) `mod` 26)
      | c >= 'a' && c <= 'z' = chr (ord 'a' + (ord c - ord 'a' + 13) `mod` 26)
      | otherwise = c

prime :: Integer -> Bool
prime n | n < 2 = False
        | n < 4 = True
        | even n = False
        | otherwise = all (\i -> n `mod` i /= 0) [3,5..floor (sqrt (fromIntegral n :: Double))]

splitOn :: Char -> String -> [String]
splitOn d s = case break (== d) s of
  (a, []) -> [a]
  (a, _:b) -> a : splitOn d b

fib :: Int -> Integer
fib n = fst (iterate (\(a,b) -> (b,a+b)) (0,1) !! n)

main :: IO ()
main = do
  line <- getLine
  let (op, rest) = break (== ' ') line
      arg = if null rest then "" else tail rest
      nums = map read (splitOn ',' arg) :: [Integer]
      r = case op of
        "echo" -> arg
        "upper" -> map toUpper arg
        "lower" -> map toLower arg
        "reverse" -> reverse arg
        "palindrome" -> if arg == reverse arg then "true" else "false"
        "rot13" -> rot13 arg
        "words" -> show (length (words arg))
        "fib" -> show (fib (read arg))
        "prime" -> if prime (read arg) then "true" else "false"
        "fact" -> show (product [2 .. read arg])
        "sum" -> show (sum nums)
        "sort" -> intercalate "," (map show (sort nums))
        _ -> "ERROR: unknown op"
  putStrLn r
