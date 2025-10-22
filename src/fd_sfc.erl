% @doc static file cache
-module(fd_sfc).

-behavior(gen_server).

-export([
    %% caller context
    start_link/0,

    %% process context
    init/1, handle_call/3, handle_cast/2, handle_info/2,
    code_change/3, terminate/2
]).

-include("$zx_include/zx_logger.hrl").

-record(e, {fs_path       :: file:filename(),
            last_modified :: file:date_time(),
            mime_type     :: string(),
            contents      :: binary()}).

-type entry() :: #e{}.

-record(s, {entries = #{ :: [entry()]}).

-type state() :: #s{}.




start_link() ->
    gen_server:start_link({local, ?MODULE}, ?MODULE, none, []).


%%-----------------------------------------------------------------------------
%% process context below this line
%%-----------------------------------------------------------------------------

%% gen_server callbacks

init(none) ->
    log(info, "starting fd_cache"),
    InitState = #s{},
    {ok, InitState}.


handle_call(Unexpected, From, State) ->
    tell("~tp: unexpected call from ~tp: ~tp", [?MODULE, Unexpected, From]),
    {noreply, State}.


handle_cast(Unexpected, State) ->
    tell("~tp: unexpected cast: ~tp", [?MODULE, Unexpected]),
    {noreply, State}.


handle_info(Unexpected, State) ->
    tell("~tp: unexpected info: ~tp", [?MODULE, Unexpected]),
    {noreply, State}.


code_change(_, State, _) ->
    {ok, State}.

terminate(_, _) ->
    ok.


%%---------------------
%% doers
%%---------------------


-spec refresh_entry(Entry) -> Result
    when Entry  :: entry(),
         Result :: {found, NewEntry :: entry()}
                 | not_found.

refresh_entry(Entry) ->
    refresh_entry(Entry, false).


-spec refresh_entry(Entry, Force) -> Result
    when Entry  :: entry(),
         Force  :: boolean(),
         Result :: {found, NewEntry :: entry()}
                 | not_found.
% @private
% Force = even if file has not been modified, still refresh contents

refresh_entry(E = #e{fs_path = Path}, Force) ->
    case file:find_file(Path) of
        {ok, _}            -> re2(E, Force);
        {error, not_found} -> not_found.
    end.

re2(E = #e{fs_path = Path, last_modified = LastModified}, _Force = false) ->
    case file:last_modified(Path) > LastModified of
        false -> {found, E};
        true  -> re2(E, true)
    end;
re2(E = #e{http_path = HttpPath}, _Force = true) ->
    new_entry(HttpPath).


-spec new_entry(HttpPath) -> Result
    when HttpPath :: binary(),
         FilePath :: 
