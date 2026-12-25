% Compares the output with test vectors written by the Go package.
% Run in this folder: swipl -g main test.pl
:- use_module(pack/prolog/arteontools).
:- if(exists_source(library(json))).
:- use_module(library(json)).
:- else.
:- use_module(library(http/json)).
:- endif.
:- use_module(library(http/html_write)).

main :-
    open('../haxe/test/vectors.json', read, In, [encoding(utf8)]),
    json_read_dict(In, Vectors, []),
    close(In),
    length(Vectors, Count),
    aggregate_all(count, (member(V, Vectors), \+ passes(V), print_failure(V)), Failed),
    aggregate_all(count, arteontools_lang(_), 18),
    aggregate_all(count, arteontools_tool(en, _, _, _), Tools), Tools > 300,
    \+ arteontools_tool(xx, _, _, _),
    arteontools_url("px-to-rem", [], 'https://arteontools.com/embed/en/px-to-rem'),
    phrase(arteontools_widget('px-to-rem', []), Tokens), Tokens = [_|_],
    phrase(arteontools_script, _),
    catch((arteontools_html(_, [], _), fail), error(instantiation_error, _), true),
    catch((arteontools_html('px-to-rem', [height("abc")], _), fail), error(type_error(_, _), _), true),
    catch((arteontools_html('px-to-rem', [border(maybe)], _), fail), error(type_error(_, _), _), true),
    Passed is Count - Failed,
    format("~d of ~d vectors passed~n", [Passed, Count]),
    ( Failed =:= 0 -> halt(0) ; halt(1) ).

passes(V) :-
    ( V.'Height' =:= 0 -> Height = [] ; Height = [height(V.'Height')] ),
    Options = [ lang(V.'Lang'), theme(V.'Theme'), color(V.'Color'), corners(V.'Corners'),
                text(V.'Text'), border(V.'Border'), credit(V.'Credit') | Height ],
    catch(( arteontools_html(V.'Slug', Options, HTML), arteontools_url(V.'Slug', Options, URL), Threw = false ),
          error(_, _), Threw = true),
    Threw == V.'Fails',
    ( Threw == true -> true ; atom_string(HTML, V.'HTML'), atom_string(URL, V.'URL') ).

print_failure(V) :-
    format("FAIL ~w ~w ~w~n", [V.'Slug', V.'Lang', V.'HTML']).
