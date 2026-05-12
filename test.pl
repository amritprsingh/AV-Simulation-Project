
:- use_module(library(plunit)).

% :- use_module(traffic_rules).

:- set_test_options([silent(false), format(log), cleanup(true)]).

:- begin_tests(scenarios).

% Re-import modules in the test environment
:- use_module(traffic_rules).

not_enter_junction_out(_A, _B, true) :-
    traffic_rules:not_enter_junction_out(a, 0).
not_enter_junction_out(_A, _B, fail) :-
    \+ traffic_rules:not_enter_junction_out(a, 0).

% --- New violation tests ---

test(rolling_stop_car, [R == true]) :-
    snapshot((
        asserta(has_sign(v1, [stop], 0)),
        asserta(speed(v1, 2, 0)),
        asserta(is_of_type(v1, car, 0)),
        ( 'traffic_rules-prolog':violates(v1, rolling_stop) -> R = true ; R = false )
    )).

test(rolling_stop_ambulance_exempt, [R == false]) :-
    snapshot((
        asserta(has_sign(v1, [stop], 0)),
        asserta(speed(v1, 3, 0)),
        asserta(is_of_type(v1, ambulance, 0)),
        ( 'traffic_rules-prolog':violates(v1, rolling_stop) -> R = true ; R = false )
    )).

test(yellow_entry_violation, [R == true]) :-
    snapshot((
        asserta(has_light(v2, [45], 0)),  % 45 = yellow
        asserta(is_in_junction(v2, 0, 0)),
        asserta(is_of_type(v2, car, 0)),
        ( 'traffic_rules-prolog':violates(v2, yellow_entry) -> R = true ; R = false )
    )).

test(yellow_entry_already_inside_ok, [R == false]) :-
    snapshot((
        asserta(has_light(v2, [45], 0)),
        asserta(is_in_junction(v2, 1, 0)),
        asserta(is_of_type(v2, car, 0)),
        ( 'traffic_rules-prolog':violates(v2, yellow_entry) -> R = true ; R = false )
    )).

test(fast_approach_red_violation, [R == true]) :-
    snapshot((
        asserta(has_light(v3, [15], 0)),  % 15 = red
        asserta(speed(v3, 8, 0)),
        asserta('traffic_rules-prolog':the_speed_limit_is(10)),  % 8 > 10 * 0.5 = 5 -> violation
        asserta(is_of_type(v3, car, 0)),
        ( 'traffic_rules-prolog':violates(v3, fast_approach_red) -> R = true ; R = false )
    )).

test(fast_approach_red_slow_ok, [R == false]) :-
    snapshot((
        asserta(has_light(v3, [15], 0)),
        asserta(speed(v3, 2, 0)),
        asserta('traffic_rules-prolog':the_speed_limit_is(10)),  % 2 < 5 -> ok
        asserta(is_of_type(v3, car, 0)),
        ( 'traffic_rules-prolog':violates(v3, fast_approach_red) -> R = true ; R = false )
    )).

test(blocking_junction_violation, [R == true]) :-
    snapshot((
        asserta(is_in_junction(v4, 1, 0)),
        asserta(speed(v4, 0, 0)),
        ( 'traffic_rules-prolog':violates(v4, blocking_junction) -> R = true ; R = false )
    )).

test(blocking_junction_moving_ok, [R == false]) :-
    snapshot((
        asserta(is_in_junction(v4, 1, 0)),
        asserta(speed(v4, 3, 0)),
        ( 'traffic_rules-prolog':violates(v4, blocking_junction) -> R = true ; R = false )
    )).

test(failed_to_yield_violation, [R == true]) :-
    snapshot((
        asserta(has_sign(v5, [stop], 0)),
        asserta(has_neighbours(v5, [car], 0)),
        asserta(speed(v5, 2, 0)),
        asserta(is_of_type(v5, car, 0)),
        ( 'traffic_rules-prolog':violates(v5, failed_to_yield) -> R = true ; R = false )
    )).

test(failed_to_yield_no_neighbours_ok, [R == false]) :-
    snapshot((
        asserta(has_sign(v5, [stop], 0)),
        asserta(has_neighbours(v5, [], 0)),
        asserta(speed(v5, 2, 0)),
        asserta(is_of_type(v5, car, 0)),
        ( 'traffic_rules-prolog':violates(v5, failed_to_yield) -> R = true ; R = false )
    )).

test(fast_approach_stop_violation, [R == true]) :-
    snapshot((
        asserta(has_sign(v1, [stop], 0)),
        asserta(speed(v1, 8, 0)),
        asserta('traffic_rules-prolog':the_speed_limit_is(10)),  % 8 > 10 * 0.5 = 5 -> violation
        asserta(is_of_type(v1, car, 0)),
        ( 'traffic_rules-prolog':violates(v1, fast_approach_stop) -> R = true ; R = false )
    )).

test(fast_approach_stop_slow_ok, [R == false]) :-
    snapshot((
        asserta(has_sign(v1, [stop], 0)),
        asserta(speed(v1, 2, 0)),
        asserta('traffic_rules-prolog':the_speed_limit_is(10)),  % 2 < 5 -> ok
        asserta(is_of_type(v1, car, 0)),
        ( 'traffic_rules-prolog':violates(v1, fast_approach_stop) -> R = true ; R = false )
    )).

test(fast_on_yellow_violation, [R == true]) :-
    snapshot((
        asserta(has_light(v2, [45], 0)),  % 45 = yellow
        asserta(speed(v2, 8, 0)),
        asserta('traffic_rules-prolog':the_speed_limit_is(10)),  % 8 > 5 -> violation
        asserta(is_of_type(v2, car, 0)),
        ( 'traffic_rules-prolog':violates(v2, fast_on_yellow) -> R = true ; R = false )
    )).

test(fast_on_yellow_slow_ok, [R == false]) :-
    snapshot((
        asserta(has_light(v2, [45], 0)),
        asserta(speed(v2, 2, 0)),
        asserta('traffic_rules-prolog':the_speed_limit_is(10)),  % 2 < 5 -> ok
        asserta(is_of_type(v2, car, 0)),
        ( 'traffic_rules-prolog':violates(v2, fast_on_yellow) -> R = true ; R = false )
    )).

test(aggressive_speeding_violation, [R == true]) :-
    snapshot((
        asserta(behaviour(v3, bad, 0)),
        asserta(speed(v3, 12, 0)),
        asserta('traffic_rules-prolog':the_speed_limit_is(10)),  % 12 > 10 -> violation
        asserta(is_of_type(v3, car, 0)),
        ( 'traffic_rules-prolog':violates(v3, aggressive_speeding) -> R = true ; R = false )
    )).

test(aggressive_speeding_good_driver_ok, [R == false]) :-
    snapshot((
        asserta(behaviour(v3, good, 0)),
        asserta(speed(v3, 12, 0)),
        asserta('traffic_rules-prolog':the_speed_limit_is(10)),
        asserta(is_of_type(v3, car, 0)),
        ( 'traffic_rules-prolog':violates(v3, aggressive_speeding) -> R = true ; R = false )
    )).

test(speeding_in_junction_violation, [R == true]) :-
    snapshot((
        asserta(is_in_junction(v4, 1, 0)),
        asserta(speed(v4, 12, 0)),
        asserta('traffic_rules-prolog':the_speed_limit_is(10)),  % 12 > 10 -> violation
        asserta(is_of_type(v4, car, 0)),
        ( 'traffic_rules-prolog':violates(v4, speeding_in_junction) -> R = true ; R = false )
    )).

test(speeding_in_junction_slow_ok, [R == false]) :-
    snapshot((
        asserta(is_in_junction(v4, 1, 0)),
        asserta(speed(v4, 8, 0)),
        asserta('traffic_rules-prolog':the_speed_limit_is(10)),  % 8 < 10 -> ok
        asserta(is_of_type(v4, car, 0)),
        ( 'traffic_rules-prolog':violates(v4, speeding_in_junction) -> R = true ; R = false )
    )).

test(blocking_ambulance_violation, [R == true]) :-
    snapshot((
        asserta(is_in_junction(v5, 1, 0)),
        asserta(has_neighbours(v5, [ambulance], 0)),
        asserta(is_of_type(v5, car, 0)),
        ( 'traffic_rules-prolog':violates(v5, blocking_ambulance) -> R = true ; R = false )
    )).

test(blocking_ambulance_no_ambulance_ok, [R == false]) :-
    snapshot((
        asserta(is_in_junction(v5, 1, 0)),
        asserta(has_neighbours(v5, [car], 0)),
        asserta(is_of_type(v5, car, 0)),
        ( 'traffic_rules-prolog':violates(v5, blocking_ambulance) -> R = true ; R = false )
    )).

test(blocking_box_violation, [R == true]) :-
    snapshot((
        asserta(is_on_yellow_box(v1, 1, 0)),
        asserta(speed(v1, 0, 0)),
        asserta(is_of_type(v1, car, 0)),
        ( 'traffic_rules-prolog':violates(v1, blocking_box) -> R = true ; R = false )
    )).

test(blocking_box_moving_ok, [R == false]) :-
    snapshot((
        asserta(is_on_yellow_box(v1, 1, 0)),
        asserta(speed(v1, 3, 0)),
        asserta(is_of_type(v1, car, 0)),
        ( 'traffic_rules-prolog':violates(v1, blocking_box) -> R = true ; R = false )
    )).

test(entered_full_box_violation, [R == true]) :-
    snapshot((
        asserta(is_on_yellow_box(v2, 1, 0)),
        asserta(box_blocked(v2, 1, 0)),
        asserta(is_of_type(v2, car, 0)),
        ( 'traffic_rules-prolog':violates(v2, entered_full_box) -> R = true ; R = false )
    )).

test(entered_full_box_clear_ok, [R == false]) :-
    snapshot((
        asserta(is_on_yellow_box(v2, 1, 0)),
        asserta(is_of_type(v2, car, 0)),
        ( 'traffic_rules-prolog':violates(v2, entered_full_box) -> R = true ; R = false )
    )).

test(blocking_emergency_exit_violation, [R == true]) :-
    snapshot((
        asserta(is_on_yellow_box(v3, 1, 0)),
        asserta(has_neighbours(v3, [ambulance], 0)),
        asserta(is_of_type(v3, car, 0)),
        ( 'traffic_rules-prolog':violates(v3, blocking_emergency_exit) -> R = true ; R = false )
    )).

test(blocking_emergency_exit_no_ambulance_ok, [R == false]) :-
    snapshot((
        asserta(is_on_yellow_box(v3, 1, 0)),
        asserta(has_neighbours(v3, [car], 0)),
        asserta(is_of_type(v3, car, 0)),
        ( 'traffic_rules-prolog':violates(v3, blocking_emergency_exit) -> R = true ; R = false )
    )).

test(speeding_in_reduced_zone_violation, [R == true]) :-
    snapshot((
        asserta(is_on_reduced_zone(v1, 1, 0)),
        asserta(speed(v1, 8, 0)),
        asserta('traffic_rules-prolog':the_zone_speed_limit_is(5)),  % 8 > 5 -> violation
        asserta(is_of_type(v1, car, 0)),
        ( 'traffic_rules-prolog':violates(v1, speeding_in_reduced_zone) -> R = true ; R = false )
    )).

test(speeding_in_reduced_zone_slow_ok, [R == false]) :-
    snapshot((
        asserta(is_on_reduced_zone(v1, 1, 0)),
        asserta(speed(v1, 3, 0)),
        asserta('traffic_rules-prolog':the_zone_speed_limit_is(5)),  % 3 < 5 -> ok
        asserta(is_of_type(v1, car, 0)),
        ( 'traffic_rules-prolog':violates(v1, speeding_in_reduced_zone) -> R = true ; R = false )
    )).

test(speeding_near_pedestrian_in_zone_violation, [R == true]) :-
    snapshot((
        asserta(is_on_reduced_zone(v2, 1, 0)),
        asserta(speed(v2, 2, 0)),
        asserta(has_neighbours(v2, [person], 0)),  % person = pedestrian shape
        asserta(is_of_type(v2, car, 0)),
        ( 'traffic_rules-prolog':violates(v2, speeding_near_pedestrian_in_zone) -> R = true ; R = false )
    )).

test(speeding_near_pedestrian_in_zone_no_ped_ok, [R == false]) :-
    snapshot((
        asserta(is_on_reduced_zone(v2, 1, 0)),
        asserta(speed(v2, 2, 0)),
        asserta(has_neighbours(v2, [], 0)),
        asserta(is_of_type(v2, car, 0)),
        ( 'traffic_rules-prolog':violates(v2, speeding_near_pedestrian_in_zone) -> R = true ; R = false )
    )).

test(bad_driver_ignoring_zone_violation, [R == true]) :-
    snapshot((
        asserta(is_on_reduced_zone(v3, 1, 0)),
        asserta(behaviour(v3, bad, 0)),
        asserta(speed(v3, 12, 0)),
        asserta('traffic_rules-prolog':the_speed_limit_is(10)),  % 12 > 10 -> violation
        asserta(is_of_type(v3, car, 0)),
        ( 'traffic_rules-prolog':violates(v3, bad_driver_ignoring_zone) -> R = true ; R = false )
    )).

test(bad_driver_ignoring_zone_good_driver_ok, [R == false]) :-
    snapshot((
        asserta(is_on_reduced_zone(v3, 1, 0)),
        asserta(behaviour(v3, good, 0)),
        asserta(speed(v3, 12, 0)),
        asserta('traffic_rules-prolog':the_speed_limit_is(10)),
        asserta(is_of_type(v3, car, 0)),
        ( 'traffic_rules-prolog':violates(v3, bad_driver_ignoring_zone) -> R = true ; R = false )
    )).

test(crossing_red_violation, [R == true]) :-
    snapshot((
        asserta(is_on_crossing(v1, 1, 0)),
        asserta(crossing_closed(1, 0)),
        asserta(is_of_type(v1, car, 0)),
        ( 'traffic_rules-prolog':violates(v1, crossing_red) -> R = true ; R = false )
    )).

test(crossing_red_open_ok, [R == false]) :-
    snapshot((
        asserta(is_on_crossing(v1, 1, 0)),
        asserta(is_of_type(v1, car, 0)),
        ( 'traffic_rules-prolog':violates(v1, crossing_red) -> R = true ; R = false )
    )).

test(speeding_at_crossing_violation, [R == true]) :-
    snapshot((
        asserta(is_on_crossing(v2, 1, 0)),
        asserta(crossing_closed(1, 0)),
        asserta(speed(v2, 8, 0)),
        asserta('traffic_rules-prolog':the_speed_limit_is(10)),  % 8 > 5 -> violation
        asserta(is_of_type(v2, car, 0)),
        ( 'traffic_rules-prolog':violates(v2, speeding_at_crossing) -> R = true ; R = false )
    )).

test(speeding_at_crossing_slow_ok, [R == false]) :-
    snapshot((
        asserta(is_on_crossing(v2, 1, 0)),
        asserta(crossing_closed(1, 0)),
        asserta(speed(v2, 2, 0)),
        asserta('traffic_rules-prolog':the_speed_limit_is(10)),  % 2 < 5 -> ok
        asserta(is_of_type(v2, car, 0)),
        ( 'traffic_rules-prolog':violates(v2, speeding_at_crossing) -> R = true ; R = false )
    )).

test(blocking_crossing_violation, [R == true]) :-
    snapshot((
        asserta(is_on_crossing(v3, 1, 0)),
        asserta(speed(v3, 0, 0)),
        asserta(is_of_type(v3, car, 0)),
        ( 'traffic_rules-prolog':violates(v3, blocking_crossing) -> R = true ; R = false )
    )).

test(blocking_crossing_moving_ok, [R == false]) :-
    snapshot((
        asserta(is_on_crossing(v3, 1, 0)),
        asserta(speed(v3, 3, 0)),
        asserta(is_of_type(v3, car, 0)),
        ( 'traffic_rules-prolog':violates(v3, blocking_crossing) -> R = true ; R = false )
    )).

% Bicycle violations: car strikes a cyclist
test(hitting_cyclist_violation, [R == true]) :-
    snapshot((
        asserta(is_nearby_bicycle(b1, 1, 0)),
        asserta(is_of_type(b1, car, 0)),
        ( 'traffic_rules-prolog':violates(b1, hitting_cyclist) -> R = true ; R = false )
    )).

test(hitting_cyclist_ambulance_exempt, [R == false]) :-
    snapshot((
        asserta(is_nearby_bicycle(b2, 1, 0)),
        asserta(is_of_type(b2, ambulance, 0)),
        ( 'traffic_rules-prolog':violates(b2, hitting_cyclist) -> R = true ; R = false )
    )).

% Truck violations: trucks use the same rules; vehicle type shows as "truck" in logs
test(truck_crossing_red_violation, [R == true]) :-
    snapshot((
        asserta(is_on_crossing(t1, 1, 0)),
        asserta(crossing_closed(1, 0)),
        asserta(is_of_type(t1, truck, 0)),
        ( 'traffic_rules-prolog':violates(t1, crossing_red) -> R = true ; R = false )
    )).

test(truck_blocking_junction_violation, [R == true]) :-
    snapshot((
        asserta(is_in_junction(t2, 1, 0)),
        asserta(speed(t2, 0, 0)),
        asserta(is_of_type(t2, truck, 0)),
        ( 'traffic_rules-prolog':violates(t2, blocking_junction) -> R = true ; R = false )
    )).

:- end_tests(scenarios).
