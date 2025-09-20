% @doc called wfchar to disambiguate from 
%
% mathematically, this is a variable like "a", "b", "c", etc
-module(wfc_wfchar).

-export_type([
    wfchar/0
]).

-export([
    validate/1,
    from_binary/1, to_binary/1
]).

% @doc
% a character is binary data that would be a valid atom
%
% [a-z][A-Za-z0-9_]+
%
% - leads with lowercase letter
% - underscores ok
% - numbers ok
% - no non-ascii chars

-opaque wfchar() :: {c, binary()}.

%%-----------------------
%% constructors/destructors
%%-----------------------

-spec validate(WfChar) -> Result
    when WfChar :: wfchar(),
         Result :: ok
                 | {error, Reason :: string()}.
% @doc validate if a candidate wfchar is well-formed and the inner binary is
% legal

validate({c, Binary}) ->
    case from_binary(Binary) of
        {ok, {c, X}} when X =:= Binary ->
            ok;
        Error ->
            Error
    end;
validate(Term) ->
    Error = wfc_utils:emsg("wfc_wfchar:validate failed; malformed wfchar: ~p", [Term]),
    {error, Error}.


-spec from_binary(Binary) -> Result
    when Binary :: binary(),
         Result :: {ok, wfchar()}
                 | {error, Reason :: string()}.
% @doc
% make sure the binary is a legal wfchar and wrap it in a {c, Binary} tuple
% @end

%% initial char must be [a-z]
from_binary(<<L:8, Rest/binary>>) when $a =< L, L =< $z ->
    new2(<<L>>, Rest);
from_binary(Char = <<L:8, _/binary>>) ->
    {error, wfc_utils:emsg("wfc_wfchar:from_binary(~p): illegal lead character: ~p", [Char, L])};
from_binary(Char) ->
    wfc_utils:err("wfc_wfchar:from_binary(~p): malformed argument", [Char]).

%% rest must be [A-Za-z0-9_]
new2(Acc, <<L:8, Rest/binary>>) when       ($A =< L andalso L =< $Z)
                                    orelse ($a =< L andalso L =< $z)
                                    orelse ($0 =< L andalso L =< $9)
                                    orelse (L =:= $_) ->
    new2(<<Acc/binary, L>>, Rest);
new2(Acc, <<>>) ->
    {ok, {c, Acc}};
new2(Acc, Rest = <<BadChar:8, _/binary>>) ->
    WholeChar = <<Acc/binary, Rest/binary>>,
    Error     = wfc_utils:emsg("wfc_wfchar:new2(~p, ~p): illegal character in wfchar: ~p; WholeChar: ~p", [Acc, Rest, BadChar, WholeChar]),
    {error, Error}.



-spec to_binary(wfchar()) -> binary().

to_binary({c, X}) -> X.
