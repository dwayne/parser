module Test.Parser.Advanced.Issue51 exposing (suite)

import Expect
import Parser.Advanced exposing (..)
import Set
import Test exposing (Test, describe, test)



--
-- The inContext example from the Parser.Advanced docs, filled in so it compiles.
--


type Context
    = Definition String


type Problem
    = ExpectingEquals
    | ExpectingFunctionName
    | ExpectingInt
    | InvalidNumber


type Expr
    = Function String (List String) Expr
    | Number Int


definition : Parser Context Problem Expr
definition =
    functionName
        |> andThen definitionBody


definitionBody : String -> Parser Context Problem Expr
definitionBody name =
    inContext (Definition name) <|
        succeed (Function name)
            |= arguments
            |. symbol (Token "=" ExpectingEquals)
            |= expression


functionName : Parser c Problem String
functionName =
    variable
        { start = Char.isLower
        , inner = Char.isAlphaNum
        , reserved = Set.fromList [ "let", "in" ]
        , expecting = ExpectingFunctionName
        }


arguments : Parser Context Problem (List String)
arguments =
    succeed []


expression : Parser Context Problem Expr
expression =
    map Number (int ExpectingInt InvalidNumber)


suite : Test
suite =
    describe "elm/parser#51"
        [ test "the inContext example parses a definition" <|
            \_ ->
                run definition "view=1"
                    |> Expect.equal (Ok (Function "view" [] (Number 1)))
        , test "a dead end inside inContext carries the context" <|
            \_ ->
                run definition "view"
                    |> Expect.equal
                        (Err
                            [ { row = 1
                              , col = 5
                              , problem = ExpectingEquals
                              , contextStack =
                                    [ { row = 1, col = 5, context = Definition "view" } ]
                              }
                            ]
                        )
        ]
