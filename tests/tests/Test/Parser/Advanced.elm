module Test.Parser.Advanced exposing (suite)

import Expect
import Parser.Advanced as P
import Test exposing (Test, describe, test)


suite : Test
suite =
    describe "Parser.Advanced"
        [ issue41Suite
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
