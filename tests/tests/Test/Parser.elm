module Test.Parser exposing (suite)

import Expect
import Parser as P
import Test exposing (Test, describe, test)

suite : Test
suite =
    describe "Parser"
        [ intSuite
        ]

intSuite : Test
intSuite =
    describe "int"
        [ test "leading zero" <|
            \_ ->
                P.run P.int "0123"
                    |> Expect.equal (Ok 0)
        ]
