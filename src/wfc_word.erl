% @doc a word is an ordset of ltrs
%
% multiplication is implied in a word
%
% empty word is 1
%
% anything times itself equals itself, so duplication is ignored
-module(wfc_word).

-export_type([
    word/0
]).

-export([
    %% constructors
    one/0,
    validate/1,
    from_ltrs/1, to_ltrs/1,
    %% ops
    mul/2, mul/1
]).

-opaque word() :: {w, ordsets:ordset(wfc_ltr:ltr())}.

%%----------------------------
%% constructor
%%----------------------------

-spec one() -> word().

one() ->
    {w, []}.


validate(_) -> error(nyi).
to_ltrs(_)  -> error(nyi).

-spec from_ltrs(Ltrs) -> Result
    when Ltrs :: list(wfc_ltr:ltr()),
         Result  :: {ok, word()}
                  | {error, Reason :: string()}.

from_ltrs(Chars) ->
    from_ltrs(ordsets:from_list(Chars), []).


%% validate each letter
from_ltrs([Ltr | Rest], Acc) ->
    case wfc_ltr:validate(Ltr) of
        ok    -> from_ltrs(Rest, [Ltr | Acc]);
        Error -> Error
    end;
% done, all good
from_ltrs([], Acc) ->
    {ok, {w, lists:reverse(Acc)}}.


%%----------------------------
%% ops
%%----------------------------

-spec mul(word(), word()) -> word().
% @doc product of two words
%
% assumes the words are valid

mul({w, X}, {w, Y}) ->
    {w, ordsets:union(X, Y)}.


-spec mul([word()]) -> word().
% @doc multiply a list of words together

mul([Word | Rest]) -> mul(Word, mul(Rest));
mul([])            -> one().
