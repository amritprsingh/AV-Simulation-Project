# AV-Simulation-Project

This project is an extension of **"Mind the Gap"** (https://arxiv.org/pdf/2412.02674) a research simulation developed
at University College London (UCL) that bridges NetLogo agent-based modelling
with SWI-Prolog logic programming via the NetProLogo extension. The original
Mind the Gap project introduced the core architecture: a NetLogo traffic
intersection populated with autonomous and human-driven cars, whose behaviour
is governed by rules written in Logical English (LE) and evaluated at runtime
through a live Prolog query interface.

All additions described in this document were made by myself (Amritpreet Singh) as an
independent extension of the original Mind the Gap codebase.

PROJECT SUMMARY
--------------------------------------------------------------------------------

This 1-year research project extends the Mind the Gap simulation as an exercise in applying
declarative logic programming to a real-time agent-based environment. The
primary goal was to explore how traffic laws — typically written in ambiguous
natural language — can be encoded as machine-readable, formally verifiable
rules using Logical English, a controlled natural language that compiles
directly to Prolog. Through this process I learned how logic programming
differs fundamentally from imperative code: rather than specifying how to
detect a violation step by step, you declare what conditions constitute one and
let the inference engine determine whether they hold. I worked iteratively,
adding new entity types (delivery trucks, bicycles), new environmental zones
(a yellow box junction, a reduced speed zone, and a railroad crossing), and a
growing library of violation rules, each verified through a companion Prolog
unit test suite. The broader ambition is to demonstrate that a hybrid
simulation of this kind — where NetLogo handles visual behaviour and Prolog
handles legal reasoning — could serve as a meaningful prototype for real-world
applications in autonomous vehicle policy testing, traffic law compliance
verification, and mixed-traffic urban planning, where the cost of discovering
edge cases in the field is high and a formal, queryable rule engine offers a
safer alternative.

HOW THE SIMULATION WORKS
--------------------------------------------------------------------------------

The simulation models a two-road intersection with one set of traffic lights
(left road) and one stop-sign-controlled road (right road), set against a
world containing a yellow box keep-clear zone, a reduced speed zone on the
north approach, and a railroad crossing on the south side. Vehicles, trucks,
pedestrians, bicycles, and ambulances move through this environment each tick.
Good-behaviour vehicles obey traffic signals, stop fully at signs, yield to
emergency vehicles and pedestrians, slow down in speed zones, and stop before
closed railroad crossings; bad-behaviour vehicles may speed, ignore zones, or
fail to yield. Each tick, static monitor agents observe approaching traffic and
pass relevant facts (speed, light colour, sign type, neighbours, position) to
a live SWI-Prolog instance via the NetProLogo bridge; Prolog evaluates the
Logical English rules compiled into traffic_rules-prolog.pl and returns whether
a violation occurred. Any vehicle committing a violation is highlighted bright
yellow in the simulation view, and the violation is recorded with its vehicle
ID, type, and context. Sliders let you control spawn frequency of each entity
type, the speed limit, acceleration and braking, traffic light timing, and
railroad crossing open/closed durations. Two UI buttons let you export the full
violation log to a Prolog file (violations.pl) or clear the in-memory log
between runs.

HOW TO RUN
--------------------------------------------------------------------------------

Requirements

- NetLogo 6.4+: https://github.com/NetLogo/NetLogo
- SWI-Prolog (with JPL): https://www.swi-prolog.org
- NetProLogo extension: https://github.com/LyzardKing/NetProLogo

Step 1 — Install NetProLogo
  - Extract the NetProLogo zip into the "extensions/netprologo" folder inside your NetLogo installation directory.
  - Confirm that "jpl.jar" is present inside that folder.

Step 2 — Configure the Java/Prolog bridge
  - NetLogo needs to know where SWI-Prolog's native JPL library lives.
  - Find the path by running in a terminal: swipl --dump-runtime-variables and reading the value of PLLIBDIR.

Step 3 — Open the model
  - Launch NetLogo and open "Traffic Intersection.nlogo" from this folder.
  - The model will automatically load "traffic_rules.pl" on startup, which in turn loads the compiled Prolog rules and the utility module.

Step 4 — Set up and run
  - Click "setup" to initialise the world, roads, zones, and crossing.
  - Adjust sliders to set entity frequencies, speed limit, and timing.
  - Click "go" to run the simulation continuously, or "go once" for one tick.
  - Watch for vehicles turning bright yellow — these have committed violations.
  - Violation messages appear in the NetLogo output/command panel as warnings.

Step 5 — Viewing violations
  - While the simulation runs, violation messages print to the output panel.
  - Click "log-violations" to write all recorded violations to "violations.pl"
    in the project folder. Open that file to read a structured Prolog listing
    of every violation with vehicle ID, type, violation name, and context.
  - Click "retract-all" to clear the in-memory violation database between runs.

Step 6 — Running unit tests (optional)
  - To verify the Prolog rules independently, open a SWI-Prolog terminal in this folder and run: swipl -g "use_module(library(plunit)), load_test_files([]), run_tests." test.pl
  - All 42 tests should pass.

ADDED FEATURES
--------------------------------------------------------------------------------

  ENTITIES
  --------
  **Delivery Trucks**
  - Large, slower vehicles ("truck" shape) that spawn on vertical roads,
    accelerate and brake at 50% and 40% of car rates respectively, and check
    lateral patches when detecting zones due to their wider footprint.
  - Trucks always have good behaviour and are subject to the same violation rules as
    cars, logging with type "truck."

  **Bicycles** 
  - Unpredictable road users that spawn from a random point on any edge
    and travel in a straight line at a random speed until they exit.
  - They ignore all signals and signs, appear in random colours, and can enter
    any part of the environment.
  - Good-behaviour vehicles detect bicycles and stop while bad-behaviour vehicles do not and can strike them.

  ENVIRONMENTAL ZONES
  -------------------
  **Yellow Box Junction**
  - A keep-clear emergency exit zone on the horizontal road coloured yellow.
  - A dark brick indicator patch above suggests a fire station or emergency bay.
  - Good drivers will not enter if the box is already occupied. 

  **Reduced Speed Zone**
  - A sky-blue zone on the southbound lane of the left vertical road.
  - Good-behaviour vehicles automatically cap their speed to half the
    main speed limit when inside.
  - Bad-behaviour vehicles may ignore it entirely.

  **Railroad Crossing**
  - A crossing on the south side spanning the full width across both
    vertical roads and the grass between them.
  - Two white rail lines and brown tie markings on grass make it visually distinct.
  - Two signal indicators (hollow white square = open, filled yellow square = closed) sit beside each road.
  - Good drivers stop before a closed crossing. 

  SLIDERS (ADDED)
  ---------------
  - freq-truck       : Controls how often delivery trucks spawn (0–100%, default 10%)
  - freq-bicycle     : Controls how often bicycles spawn from random edges (0–100%, default 5%)
  - crossing-open    : How long the railroad signal stays open in units of 100 ticks (1–20)
  - crossing-yellow  : How long the railroad signal stays closed (train passing) in units of 100 ticks (1–20)

  MISCELLANEOUS FEATURES
  ---------------
  **Violation colour coding**
  - Any vehicle (car, truck, AV, ambulance, human, bad driver) that commits any
    violation turns bright yellow immediately

  **Persistent violation log**
  - The "log-violations" button writes violations.pl, a structured Prolog file
    listing every violation recorded since the last retract-all.
    
  **Deduplication**
  - The violation system (add_violation/4 in utils/utils.pl) will not log the
    same violation for the same vehicle more than once per session

BASIC TRAFFIC LAWS FOLLOWED (GOOD BEHAVIOUR)
--------------------------------------------------------------------------------

  **Signals and Signs**
    - Stop and wait at red lights before entering the junction.
    - Yield at yellow lights if not already inside the junction.
    - Come to a complete stop (speed = 0) before passing a stop sign.
    - Yield at a stop sign if another vehicle is approaching.

  **Right of Way**
    - Always give way to approaching ambulances.
    - Always give way to pedestrians crossing.

  **Zones**
    - Cap speed to half the speed limit inside the reduced speed zone.
    - Do not enter the yellow box junction if it is already occupied.
    - Stop before a closed railroad crossing and wait for it to reopen.

  **Cyclists**
    - Detect bicycles on the next patch ahead and stop to avoid striking them.

VIOLATION RULES DETECTED
--------------------------------------------------------------------------------

  **SIGNAL VIOLATION**S
  
  - Red light              : Vehicle enters the junction while the light is red.
  - Yellow entry           : Vehicle enters the junction on yellow without already
                         being inside.
  - Fast approach red      : Vehicle approaching a red light at more than 50% of
                         the speed limit.
  - Fast on yellow         : Vehicle travelling at more than 50% of the speed limit
                         while the light is yellow.

  **STOP SIGN VIOLATIONS**
  
  - Rolling stop           : Vehicle passes a stop sign without fully stopping
                         (speed > 0).
  - Fast approach stop     : Vehicle approaching a stop sign at more than 50% of
                         the speed limit.
  - Failed to yield        : Vehicle moving through a stop sign while another
                         vehicle is approaching.

  **SPEED VIOLATIONS**
  
  - Speeding               : Vehicle exceeds the speed limit plus the allowed
                         tolerance margin (25% of limit).
  - Aggressive speeding    : Bad-behaviour vehicle exceeds the speed limit with no
                         tolerance allowed.
  - Speeding in junction   : Vehicle inside the intersection travelling above the
                         speed limit.

  **JUNCTION / BLOCKING VIOLATIONS**
  
  - Blocking junction      : Vehicle is stopped (speed < 0.1) inside the
                         intersection, obstructing cross-traffic.
  - Blocking ambulance     : Non-ambulance vehicle inside the junction while an
                         ambulance is approaching.

  **YELLOW BOX VIOLATIONS**
  
  - Blocking box           : Vehicle has stopped on the yellow keep-clear zone.
  - Entered full box       : Vehicle entered the yellow box while another vehicle
                         already occupied it.
  - Blocking emergency exit  : Vehicle on the yellow box while an ambulance is
                         approaching, blocking the emergency exit path.

  **REDUCED SPEED ZONE VIOLATIONS**
  
  - Speeding in reduced zone  : Vehicle exceeds the zone speed limit (half the main
                         speed limit) inside the sky-blue zone.
  - Speeding near pedestrian  : Vehicle moving at any speed in the reduced zone
                         while a pedestrian is detected nearby.
  - Bad driver ignoring zone  : Bad-behaviour vehicle exceeds the full main speed
                         limit inside the reduced speed zone.

  **RAILROAD CROSSING VIOLATIONS**
  
  - Crossing red           : Vehicle is on the crossing while the signal is closed
                         (train passing).
  - Speeding at crossing   : Vehicle on a closed crossing travelling at more than
                         50% of the speed limit.
  - Blocking crossing      : Vehicle stopped on the railroad crossing regardless of
                         signal state (always dangerous).

  **CYCLIST VIOLATIONS**
  
  - Hitting cyclist        : Vehicle (car or truck) occupies the same patch as a
                         bicycle. The bicycle is removed and the vehicle is
                         flagged. Ambulances are exempt.

**Simulation Example**
--------------------------------------------------------------------------------
![Simulation Run](sim_run.png)
