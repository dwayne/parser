module Test.Parser.Issue26 exposing (suite)

import Expect
import Parser exposing (..)
import Test exposing (Test, describe, test)


type Value
    = Date Int Int Int
    | Year Int



--
-- A date like 2026-12-10, or just a year like 2026.
--
-- The key idea: use `backtrackable` while the input could still go either
-- way, then `commit` once you have seen what picks the branch.
--
-- Both a date and a year start with an int, so the date branch is
-- backtrackable up to the first "-". Only a date has a "-" there, so that is
-- where we commit. From then on, a dead end is reported where it happens
-- instead of `oneOf` backtracking to try a year.
--


value : Parser Value
value =
    oneOf
        [ succeed Date
            |= backtrackable int
            |. backtrackable (symbol "-")
            |. commit ()
            |= int
            |. symbol "-"
            |= int
        , map Year int
        ]



--
-- The same parser without commit.
--


valueWithoutCommit : Parser Value
valueWithoutCommit =
    oneOf
        [ succeed Date
            |= backtrackable int
            |. backtrackable (symbol "-")
            |= int
            |. symbol "-"
            |= int
        , map Year int
        ]


parse : Parser a -> String -> Result (List DeadEnd) a
parse parser =
    run (parser |. end)


suite : Test
suite =
    describe "elm/parser#26"
        [ test "parses a date" <|
            \_ ->
                parse value "2026-12-10"
                    |> Expect.equal (Ok (Date 2026 12 10))
        , test "backtracks to a year when there is no \"-\"" <|
            \_ ->
                parse value "2026"
                    |> Expect.equal (Ok (Year 2026))
        , test "after commit, a dead end is reported where it happens" <|
            \_ ->
                parse value "2026-xx"
                    |> Expect.equal
                        (Err [ { row = 1, col = 6, problem = ExpectingInt } ])
        , test "without commit, oneOf backtracks to the year and the dead end moves" <|
            \_ ->
                parse valueWithoutCommit "2026-xx"
                    |> Expect.equal
                        (Err [ { row = 1, col = 5, problem = ExpectingEnd } ])
        ]
