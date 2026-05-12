:- module(utils, []).

:- use_module(netlogo).

%% Rules to bridge prolog and Logo

:- dynamic violation/4.

:- prolog_load_context(directory, Dir),
   asserta(user:log_path(Dir)).

log(crossing, Self, CarType, LightNum) :-
    (
        (
            color(LightNum, red),
            swritef(Message, '%w %w crossed with %w light.', [CarType, Self, red]),
            print_message(warning, Message)
        )
        ;   true
    ).

log(give_way, Self, CarType, X, LightNum) :-
    color(LightNum, Light),
    swritef(Message, '%w %w has given way to %w at a %w light.', [CarType, Self, X, Light]),
    print_message(warning, Message).

log(stop, Self, CarType, X) :-
    swritef(Message, '%w %w has given way to %w at a stop sign.', [CarType, Self, X]),
    print_message(warning, Message).

log(yellow, Self, CarType, LightNum, X, Y) :-
    color(LightNum, Light),
    swritef(Message, '%w %w crossed with a %w light seen at position %w %w.', [CarType, Self, Light, X, Y]),
    print_message(warning, Message).


add_violation(Vehicle, CarType, Violation, Context) :-
    % Context is anonymous to avoid repeating the same violation.
    (   violation(Vehicle, CarType, Violation, _)
    ->  true
    ;   assertz(violation(Vehicle, CarType, Violation, Context)),
        violation_message(Violation, Vehicle, CarType, Context, Message),
        print_message(warning, Message)
    ).

violation_message('entering the junction', Vehicle, CarType, _, Message) :-
    swritef(Message, 'VIOLATION [red light] %w %w ran a red light.', [CarType, Vehicle]).
violation_message(speeding, Vehicle, CarType, Speed, Message) :-
    swritef(Message, 'VIOLATION [speeding] %w %w exceeded speed limit (speed: %w).', [CarType, Vehicle, Speed]).
violation_message(rolling_stop, Vehicle, CarType, Speed, Message) :-
    swritef(Message, 'VIOLATION [rolling stop] %w %w rolled through stop sign (speed: %w).', [CarType, Vehicle, Speed]).
violation_message(yellow_entry, Vehicle, CarType, _, Message) :-
    swritef(Message, 'VIOLATION [yellow entry] %w %w entered junction on yellow light.', [CarType, Vehicle]).
violation_message(fast_approach_red, Vehicle, CarType, Speed, Message) :-
    swritef(Message, 'VIOLATION [fast approach] %w %w approached red light too fast (speed: %w).', [CarType, Vehicle, Speed]).
violation_message(blocking_junction, Vehicle, CarType, Speed, Message) :-
    swritef(Message, 'VIOLATION [blocking] %w %w is blocking the junction (speed: %w).', [CarType, Vehicle, Speed]).
violation_message(failed_to_yield, Vehicle, CarType, Speed, Message) :-
    swritef(Message, 'VIOLATION [failed yield] %w %w failed to yield at stop sign (speed: %w).', [CarType, Vehicle, Speed]).
violation_message(fast_approach_stop, Vehicle, CarType, Speed, Message) :-
    swritef(Message, 'VIOLATION [fast stop approach] %w %w approached stop sign too fast (speed: %w).', [CarType, Vehicle, Speed]).
violation_message(fast_on_yellow, Vehicle, CarType, Speed, Message) :-
    swritef(Message, 'VIOLATION [fast on yellow] %w %w moving too fast on yellow light (speed: %w).', [CarType, Vehicle, Speed]).
violation_message(aggressive_speeding, Vehicle, CarType, Speed, Message) :-
    swritef(Message, 'VIOLATION [aggressive speeding] bad driver %w %w speeding over limit (speed: %w).', [CarType, Vehicle, Speed]).
violation_message(speeding_in_junction, Vehicle, CarType, Speed, Message) :-
    swritef(Message, 'VIOLATION [junction speed] %w %w speeding inside junction (speed: %w).', [CarType, Vehicle, Speed]).
violation_message(blocking_ambulance, Vehicle, CarType, _, Message) :-
    swritef(Message, 'VIOLATION [blocking ambulance] %w %w blocking ambulance path inside junction.', [CarType, Vehicle]).
violation_message(blocking_box, Vehicle, CarType, Speed, Message) :-
    swritef(Message, 'VIOLATION [yellow box] %w %w stopped on emergency keep-clear zone (speed: %w).', [CarType, Vehicle, Speed]).
violation_message(entered_full_box, Vehicle, CarType, Speed, Message) :-
    swritef(Message, 'VIOLATION [yellow box] %w %w entered occupied emergency keep-clear zone (speed: %w).', [CarType, Vehicle, Speed]).
violation_message(blocking_emergency_exit, Vehicle, CarType, _, Message) :-
    swritef(Message, 'VIOLATION [emergency exit] %w %w blocking emergency vehicle exit path.', [CarType, Vehicle]).
violation_message(speeding_in_reduced_zone, Vehicle, CarType, Speed, Message) :-
    swritef(Message, 'VIOLATION [speed zone] %w %w exceeded zone speed limit (speed: %w).', [CarType, Vehicle, Speed]).
violation_message(speeding_near_pedestrian_in_zone, Vehicle, CarType, Speed, Message) :-
    swritef(Message, 'VIOLATION [speed zone] %w %w moving near pedestrian in reduced zone (speed: %w).', [CarType, Vehicle, Speed]).
violation_message(bad_driver_ignoring_zone, Vehicle, CarType, Speed, Message) :-
    swritef(Message, 'VIOLATION [speed zone] bad driver %w %w ignoring reduced zone (speed: %w).', [CarType, Vehicle, Speed]).
violation_message(crossing_red, Vehicle, CarType, _, Message) :-
    swritef(Message, 'VIOLATION [crossing] %w %w crossed railroad crossing on closed signal.', [CarType, Vehicle]).
violation_message(speeding_at_crossing, Vehicle, CarType, Speed, Message) :-
    swritef(Message, 'VIOLATION [crossing] %w %w speeding at closed railroad crossing (speed: %w).', [CarType, Vehicle, Speed]).
violation_message(blocking_crossing, Vehicle, CarType, Speed, Message) :-
    swritef(Message, 'VIOLATION [crossing] %w %w stopped on railroad crossing (speed: %w).', [CarType, Vehicle, Speed]).
violation_message(hitting_cyclist, Vehicle, CarType, _, Message) :-
    swritef(Message, 'VIOLATION [cyclist] %w %w struck a cyclist.', [CarType, Vehicle]).

log_violations :-
    log_path(Path),
    string_concat(Path, '/violations.pl', PathFull),
    atom_string(PathAtom, PathFull),
    % prolog_load_context(directory, Path),
    % print_message(warning, Path),
    tell(PathAtom), write(':- dynamic violation/4.'), nl, listing(violation/4), told.