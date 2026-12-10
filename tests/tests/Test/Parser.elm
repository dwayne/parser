module Test.Parser exposing (suite)

import Expect
import Parser as P exposing ((|.), (|=), Parser, Problem(..))
import Test exposing (Test, describe, test)


suite : Test
suite =
    describe "Parser"
        [ issue12Suite
        , issue24Suite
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


issue24Suite : Test
issue24Suite =
    describe "elm/parser#24"
        [ test "getIndent is 1 outside any withIndent" <|
            \_ ->
                P.run P.getIndent ""
                    |> Expect.equal (Ok 1)
        , test "withIndent does not leak out of the parser it wraps" <|
            \_ ->
                let
                    insideAndOutside : Parser ( Int, Int )
                    insideAndOutside =
                        P.succeed Tuple.pair
                            |= P.withIndent 4 P.getIndent
                            |= P.getIndent
                in
                P.run insideAndOutside ""
                    |> Expect.equal (Ok ( 4, 1 ))
        ]
