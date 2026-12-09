module Test.Parser exposing (suite)

import Expect
import Parser as P exposing ((|.), Parser, Problem(..))
import Test exposing (Test, describe, test)


suite : Test
suite =
    describe "Parser"
        [ issue12Suite
        ]


issue12Suite : Test
issue12Suite =
    describe "elm/parser#12" <|
        let
            elmFloat : Parser Float
            elmFloat =
                P.oneOf
                    [ P.symbol "."
                        |> P.andThen (\_ -> P.problem message)
                    , P.float
                    ]

            message : String
            message =
                "floating point numbers must start with a digit, like 0.25"
        in
        [ test "no leading decimal point" <|
            \_ ->
                P.run elmFloat ".123"
                    |> Expect.equal (Err [ { row = 1, col = 2, problem = Problem message } ])
        ]
