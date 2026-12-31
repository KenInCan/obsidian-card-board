module GlobalSettingsTests exposing (suite)

import DefaultColumnNames
import Expect
import GlobalSettings
import Helpers.DecodeHelpers as DecodeHelpers
import Test exposing (..)
import Time
import TsJson.Encode as TsEncode


suite : Test
suite =
    concat
        [ default
        , encodeDecode
        , includeIndentedTasks
        , taskCompletionSettings
        ]


default : Test
default =
    describe "default"
        [ test "has ObsidianCardBoard update format" <|
            \() ->
                GlobalSettings.default
                    |> Expect.equal
                        { defaultColumnNames = DefaultColumnNames.default
                        , filters = []
                        , firstDayOfWeek = GlobalSettings.FromLocale
                        , ignoreFileNameDates = False
                        , includeIndentedTasks = True
                        , taskCompletionFormat = GlobalSettings.ObsidianCardBoard
                        , taskCompletionInLocalTime = True
                        , taskCompletionShowUtcOffset = True
                        }
        ]


encodeDecode : Test
encodeDecode =
    describe "encoding and decoding GlobalSettings"
        [ test "can decode an encoded string back to the original" <|
            \() ->
                { defaultColumnNames =
                    { today = Just "Do Today"
                    , tomorrow = Nothing
                    , future = Just "The Future"
                    , undated = Nothing
                    , otherTags = Just "The Others"
                    , untagged = Nothing
                    , completed = Just "Done"
                    }
                , filters = []
                , firstDayOfWeek = GlobalSettings.SpecificWeekday Time.Wed
                , ignoreFileNameDates = True
                , includeIndentedTasks = True
                , taskCompletionFormat = GlobalSettings.ObsidianCardBoard
                , taskCompletionInLocalTime = False
                , taskCompletionShowUtcOffset = False
                }
                    |> TsEncode.runExample GlobalSettings.encoder
                    |> .output
                    |> DecodeHelpers.runDecoder GlobalSettings.v_0_13_0_decoder
                    |> .decoded
                    |> Expect.equal
                        (Ok
                            { defaultColumnNames =
                                { today = Just "Do Today"
                                , tomorrow = Nothing
                                , future = Just "The Future"
                                , undated = Nothing
                                , otherTags = Just "The Others"
                                , untagged = Nothing
                                , completed = Just "Done"
                                }
                            , filters = []
                            , firstDayOfWeek = GlobalSettings.SpecificWeekday Time.Wed
                            , ignoreFileNameDates = True
                            , includeIndentedTasks = True
                            , taskCompletionFormat = GlobalSettings.ObsidianCardBoard
                            , taskCompletionInLocalTime = False
                            , taskCompletionShowUtcOffset = False
                            }
                        )
        ]


includeIndentedTasks : Test
includeIndentedTasks =
    let
        decode : String -> Result String Bool
        decode field =
            ("""{"defaultColumnNames":{"today":"","tomorrow":"","future":"","undated":"","otherTags":"","untagged":"","completed":""},"filters":[],"firstDayOfWeek":"FromLocale","ignoreFileNameDates":false,""" ++ field ++ """"taskCompletionFormat":"ObsidianCardBoard","taskCompletionInLocalTime":true,"taskCompletionShowUtcOffset":true}""")
                |> DecodeHelpers.runDecoder GlobalSettings.v_0_13_0_decoder
                |> .decoded
                |> Result.map .includeIndentedTasks
                |> Result.mapError (always "failed")
    in
    describe "includeIndentedTasks"
        [ test "is True for settings saved before it was added" <|
            \() ->
                decode ""
                    |> Expect.equal (Ok True)
        , test "decodes False" <|
            \() ->
                decode "\"includeIndentedTasks\":false,"
                    |> Expect.equal (Ok False)
        ]


taskCompletionSettings : Test
taskCompletionSettings =
    describe "taskCompletionSettings"
        [ test "returns the format, local time and utc offset settings" <|
            \() ->
                { defaultColumnNames = DefaultColumnNames.default
                , filters = []
                , firstDayOfWeek = GlobalSettings.FromLocale
                , ignoreFileNameDates = False
                , includeIndentedTasks = True
                , taskCompletionFormat = GlobalSettings.ObsidianDataview
                , taskCompletionInLocalTime = True
                , taskCompletionShowUtcOffset = False
                }
                    |> GlobalSettings.taskCompletionSettings
                    |> Expect.equal
                        { format = GlobalSettings.ObsidianDataview
                        , inLocalTime = True
                        , showUtcOffset = False
                        }
        ]
