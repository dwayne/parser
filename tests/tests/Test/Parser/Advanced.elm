module Test.Parser.Advanced exposing (suite)

import Expect
import Parser.Advanced as P exposing ((|.), (|=))
import Test exposing (Test, describe, test)


suite : Test
suite =
    describe "Parser.Advanced"
        [ issue41Suite

        --
        -- elm/parser#53 is the root cause of elm/parser#46 and elm/parser#2
        --
        , issue53Suite
        , issue46Suite
        , issue2Suite
        ]


type Issue41Problem
    = I41_ExpectingNumber
    | I41_InvalidNumber
    | I41_NoFloats


issue41Suite : Test
issue41Suite =
    describe "elm/parser#41"
        [ test "number reports the float handler's own problem" <|
            \_ ->
                P.run
                    (P.number
                        { int = Ok identity
                        , hex = Err I41_InvalidNumber
                        , octal = Err I41_InvalidNumber
                        , binary = Err I41_InvalidNumber
                        , float = Err I41_NoFloats
                        , invalid = I41_InvalidNumber
                        , expecting = I41_ExpectingNumber
                        }
                    )
                    "1.5"
                    |> Result.mapError (List.map .problem)
                    |> Expect.equal (Err [ I41_NoFloats ])
        ]


issue53Suite : Test
issue53Suite =
    describe "elm/parser#53"
        [ test "chompUntil leaves row/col at the start of the match" <|
            \_ ->
                P.run
                    (P.succeed Tuple.pair
                        |. P.chompUntil (P.Token "42" ())
                        |= P.getOffset
                        |= P.getPosition
                    )
                    "Is 42 the answer?"
                    |> Expect.equal (Ok ( 3, ( 1, 4 ) ))
        , test "chompUntilEndOr leaves row/col at the start of the match" <|
            \_ ->
                P.run
                    (P.succeed Tuple.pair
                        |. P.chompUntilEndOr "\n"
                        |= P.getOffset
                        |= P.getPosition
                    )
                    "abc\ndef"
                    |> Expect.equal (Ok ( 3, ( 1, 4 ) ))
        ]


issue46Suite : Test
issue46Suite =
    describe "elm/parser#46"
        [ test "lineComment followed by spaces counts the newline once" <|
            \_ ->
                P.run
                    (P.succeed Tuple.pair
                        |. P.lineComment (P.Token "--" ())
                        |. P.spaces
                        |= P.getOffset
                        |= P.getPosition
                    )
                    "-- hi\nx"
                    |> Expect.equal (Ok ( 6, ( 2, 1 ) ))
        ]


issue2Suite : Test
issue2Suite =
    describe "elm/parser#2"
        [ test "NotNestable multiComment consumes the closing token" <|
            \_ ->
                P.run
                    (P.succeed Tuple.pair
                        |. P.multiComment (P.Token "/*" ()) (P.Token "*/" ()) P.NotNestable
                        |= P.getOffset
                        |= P.getPosition
                    )
                    "/* hi */x"
                    |> Expect.equal (Ok ( 8, ( 1, 9 ) ))
        , test "NotNestable multiComment spanning lines" <|
            \_ ->
                P.run
                    (P.succeed Tuple.pair
                        |. P.multiComment (P.Token "/*" ()) (P.Token "*/" ()) P.NotNestable
                        |= P.getOffset
                        |= P.getPosition
                    )
                    "/* a\nb */x"
                    |> Expect.equal (Ok ( 9, ( 2, 5 ) ))
        ]
