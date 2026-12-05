-module(day05_ffi).

-export([read_file/1, get_args/0]).

read_file(Path) ->
    case file:read_file(Path) of
        {ok, Bin} -> {ok, Bin};
        {error, _Reason} -> {error, nil}
    end.

get_args() ->
    [ unicode:characters_to_binary(Arg)
      || Arg <- init:get_plain_arguments() ].
