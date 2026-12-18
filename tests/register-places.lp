%* Assertion tests for the places of the registers (secdeva/calculations/registerPlaces)

Run from the project root:

    cyberismo calc run tests/register-places.lp

The tests pass when "results" is empty. Each result is one failed assertion.

The tests cover:
- the registers that each phase page of "Test project" shows, all of the same
  project,
- the items of a register on a phase page that fail policy checks: at most
  five are listed, and the number of the others,
- the order of the registers: the project2 template is in order, and the ranks
  that the update button gives to a project of the earlier template, program
  by program, until the registers are in order. Synthetic projects hold the
  state before each program. A register without a place is not ranked, and a
  project in any order gets at least one rank from each program.
*%

secdeva_test_project(Title, Project) :-
    field(Project, "title", Title),
    secdeva_project2(Project).

%
% The registers of each phase
%

secdeva_test_phaseCount("secdeva_phase_foundation", 1).
secdeva_test_phaseCount("secdeva_phase_design", 6).
secdeva_test_phaseCount("secdeva_phase_implementation", 3).
secdeva_test_phaseCount("secdeva_phase_verification", 3).
secdeva_test_phaseCount("secdeva_phase_releases", 3).
secdeva_test_phaseCount("secdeva_phase_operations", 3).

secdeva_test_testPhase(PhaseIdentifier, Phase) :-
    secdeva_test_project("Test project", Project),
    parent(Phase, Project),
    field(Phase, "base/fieldTypes/identifier", PhaseIdentifier).

secdeva_test_failure(PhaseIdentifier, "the phase page of Test project does not show the right number of registers") :-
    secdeva_test_phaseCount(PhaseIdentifier, N),
    secdeva_test_testPhase(PhaseIdentifier, Phase),
    #count { Register : secdeva_phasePageRegister(Phase, Register, _) } != N.

secdeva_test_failure(Title, "a phase page shows a register of another project") :-
    secdeva_phasePageRegister(Phase, Register, _),
    secdeva_closestProject(Phase, Project),
    not secdeva_closestProject(Register, Project),
    field(Register, "title", Title).

secdeva_test_failure(Title, "a register with a place on a phase page has no text for the phase") :-
    secdeva_registerPhase(Identifier, PhaseIdentifier, _),
    not secdeva_registerPhaseText(Identifier, PhaseIdentifier, _),
    Title = Identifier.

% The Meetings page is not a phase.

secdeva_test_failure("secdeva_phase_meetings", "the Meetings page shows registers") :-
    secdeva_test_testPhase("secdeva_phase_meetings", Page),
    secdeva_phasePageRegister(Page, _, _).

%
% The failed items of a register on a phase page
%
% The asset register of Test project has six items that fail policy checks.
% The report template lists five and gives the number of the others: the
% report case phase-lists-design checks it.

secdeva_test_assets(Register) :-
    secdeva_test_project("Test project", Project),
    field(Register, "base/fieldTypes/identifier", "secdeva_register_assets"),
    secdeva_closestProject(Register, Project).

secdeva_test_failure("Assets", "the assets of Test project do not have six failed items") :-
    secdeva_test_assets(Register),
    #count { Item : secdeva_registerFailedItem(Register, Item, _) } != 6.

secdeva_test_failure(Title, "an item without failed checks is listed as failed") :-
    secdeva_registerFailedItem(_, Item, _),
    not base_policyCheckFailure(Item, _, _, _),
    field(Item, "title", Title).

%
% The order of the registers
%

% The project2 template is not a project, so its order is checked from the
% ranks of the cards under its card "Registers".

secdeva_test_templateRegister(Card, N, Rank) :-
    field(Registers, "base/fieldTypes/identifier", "secdeva_registers"),
    ancestor(Registers, secdeva_hfh3g4u2),
    parent(Card, Registers),
    field(Card, "base/fieldTypes/identifier", Identifier),
    secdeva_registerOrder(Identifier, N),
    field(Card, "rank", Rank).

secdeva_test_failure(Title, "the registers of the project2 template are not in order") :-
    secdeva_test_templateRegister(Card, N, Rank),
    secdeva_test_templateRegister(_, OtherN, OtherRank),
    OtherN < N,
    OtherRank > Rank,
    field(Card, "title", Title).

secdeva_test_failure(secdeva_hfh3g4u2, "the project2 template does not give a place to all its registers") :-
    #count { Card : secdeva_test_templateRegister(Card, _, _) } != 10.

% Synthetic projects: ord0 has the order of the earlier template. ord1 and ord2
% have the order after the first and the second program of the button. ord3 is
% in order. ordRev is in the reverse order. Each has a card "Registers" with a
% register of each identifier, at the position (the rank) of the fact.
% ord0 also has a register of an extension module without a place.

secdeva_test_place(ord0, "secdeva_register_assets", "a").
secdeva_test_place(ord0, "secdeva_register_risks", "b").
secdeva_test_place(ord0, "secdeva_register_security-issues", "c").
secdeva_test_place(ord0, "secdeva_register_security-requirements", "d").
secdeva_test_place(ord0, "secdeva_register_solution-structure", "e").
secdeva_test_place(ord0, "secdeva_register_technology-assessments", "f").
secdeva_test_place(ord0, "secdeva_register_compliance-controls", "g").
secdeva_test_place(ord0, "secdeva_register_periodic-reviews", "h").
secdeva_test_place(ord0, "secdeva_register_decisions", "i").
secdeva_test_place(ord0, "secdeva_register_internal-controls", "j").
secdeva_test_place(ord0, "secdeva_test_extension-register", "ba").

secdeva_test_place(ord1, "secdeva_register_assets", "a").
secdeva_test_place(ord1, "secdeva_register_solution-structure", "b").
secdeva_test_place(ord1, "secdeva_register_technology-assessments", "c").
secdeva_test_place(ord1, "secdeva_register_risks", "d").
secdeva_test_place(ord1, "secdeva_register_security-requirements", "e").
secdeva_test_place(ord1, "secdeva_register_compliance-controls", "f").
secdeva_test_place(ord1, "secdeva_register_periodic-reviews", "g").
secdeva_test_place(ord1, "secdeva_register_decisions", "h").
secdeva_test_place(ord1, "secdeva_register_security-issues", "i").
secdeva_test_place(ord1, "secdeva_register_internal-controls", "j").

secdeva_test_place(ord2, "secdeva_register_assets", "a").
secdeva_test_place(ord2, "secdeva_register_solution-structure", "b").
secdeva_test_place(ord2, "secdeva_register_technology-assessments", "c").
secdeva_test_place(ord2, "secdeva_register_risks", "d").
secdeva_test_place(ord2, "secdeva_register_security-requirements", "e").
secdeva_test_place(ord2, "secdeva_register_periodic-reviews", "f").
secdeva_test_place(ord2, "secdeva_register_decisions", "g").
secdeva_test_place(ord2, "secdeva_register_security-issues", "h").
secdeva_test_place(ord2, "secdeva_register_compliance-controls", "i").
secdeva_test_place(ord2, "secdeva_register_internal-controls", "j").

secdeva_test_place(ord3, Identifier, Rank) :-
    secdeva_registerOrder(Identifier, N),
    Rank = @concatenate("r", N + 100).

secdeva_test_place(ordRev, Identifier, Rank) :-
    secdeva_registerOrder(Identifier, N),
    Rank = @concatenate("r", 1000 - N).

% The ranks that each program gives: secdeva_test_rank(Project, Identifier,
% AfterIdentifier).

secdeva_test_rank(ord0, "secdeva_register_risks", "secdeva_register_technology-assessments").
secdeva_test_rank(ord0, "secdeva_register_security-issues", "secdeva_register_decisions").
secdeva_test_rank(ord1, "secdeva_register_compliance-controls", "secdeva_register_security-issues").
secdeva_test_rank(ord2, "secdeva_register_periodic-reviews", "secdeva_register_compliance-controls").

secdeva_test_orderProject(ord0;ord1;ord2;ord3;ordRev).

projectCard(P) :- secdeva_test_orderProject(P).
field(P, "cardType", "secdeva/cardTypes/project2") :- secdeva_test_orderProject(P).
field(P, "title", P) :- secdeva_test_orderProject(P).
field(P, "secdeva/fieldTypes/guidedSetUp", "false") :- secdeva_test_orderProject(P).

projectCard((P, registers)) :- secdeva_test_orderProject(P).
parent((P, registers), P) :- secdeva_test_orderProject(P).
field((P, registers), "cardType", "secdeva/cardTypes/register") :- secdeva_test_orderProject(P).
field((P, registers), "base/fieldTypes/identifier", "secdeva_registers") :- secdeva_test_orderProject(P).
field((P, registers), "title", "Registers") :- secdeva_test_orderProject(P).

projectCard((P, Identifier)) :- secdeva_test_place(P, Identifier, _).
parent((P, Identifier), (P, registers)) :- secdeva_test_place(P, Identifier, _).
field((P, Identifier), "cardType", "secdeva/cardTypes/register") :- secdeva_test_place(P, Identifier, _).
field((P, Identifier), "base/fieldTypes/identifier", Identifier) :- secdeva_test_place(P, Identifier, _).
field((P, Identifier), "title", Identifier) :- secdeva_test_place(P, Identifier, _).
field((P, Identifier), "rank", Rank) :- secdeva_test_place(P, Identifier, Rank).

secdeva_test_failure(P, "the synthetic project is not a project2") :-
    secdeva_test_orderProject(P),
    not secdeva_project2(P).

secdeva_test_failure((P, Identifier), "the update button does not give the expected rank") :-
    secdeva_test_rank(P, Identifier, After),
    not secdeva_registerRank(P, (P, Identifier), (P, After)).

secdeva_test_failure((P, Card), "the update button gives a rank that is not expected") :-
    secdeva_test_orderProject(P),
    P != ordRev,
    secdeva_registerRank(P, (P, Card), (P, After)),
    not secdeva_test_rank(P, Card, After).

secdeva_test_failure((P, Card), "a program ranks a register after a register that it also ranks") :-
    secdeva_registerRank(P, _, Card),
    secdeva_registerRank(P, Card, _).

secdeva_test_failure(ord0, "a register without a place has a place") :-
    secdeva_registerPlace(ord0, (ord0, "secdeva_test_extension-register"), _, _).

secdeva_test_failure(ord3, "a project in order is out of order") :-
    secdeva_registerOutOfOrder(ord3, _).

secdeva_test_failure(ord3, "a project in order needs an update") :-
    secdeva_projectButtonUpdate(ord3).

secdeva_test_failure(ord0, "a project out of order does not need an update") :-
    not secdeva_projectButtonUpdate(ord0).

secdeva_test_failure(P, "a program of the button ranks nothing in a project out of order") :-
    secdeva_test_orderProject(P),
    secdeva_registerOutOfOrder(P, _),
    not secdeva_registerRank(P, _, _).

result((Subject, Reason)) :- secdeva_test_failure(Subject, Reason).

% A legacy project inside a project2: nest has a Design phase, Registers, and a
% risk register. Its child legacy is a secdeva/cardTypes/project with its own
% Design phase, Registers, and risk register. The closest project of the cards
% of legacy is both projects (secdeva_outerProject in
% secdeva/calculations/projectUpdate), but the phase page and the order of nest
% must not use the cards of legacy, and the phase page of legacy must not show
% the registers of nest.

projectCard(nest; (nest, design); (nest, registers); (nest, risks);
            legacy; (legacy, design); (legacy, registers); (legacy, risks)).
parent((nest, design), nest).
parent((nest, registers), nest).
parent((nest, risks), (nest, registers)).
parent(legacy, nest).
parent((legacy, design), legacy).
parent((legacy, registers), legacy).
parent((legacy, risks), (legacy, registers)).
field(nest, "cardType", "secdeva/cardTypes/project2").
field(legacy, "cardType", "secdeva/cardTypes/project").
field((P, design), "cardType", "secdeva/cardTypes/phase") :- P = (nest; legacy).
field((P, design), "base/fieldTypes/identifier", "secdeva_phase_design") :- P = (nest; legacy).
field((P, registers), "cardType", "secdeva/cardTypes/register") :- P = (nest; legacy).
field((P, registers), "base/fieldTypes/identifier", "secdeva_registers") :- P = (nest; legacy).
field((P, risks), "cardType", "secdeva/cardTypes/riskRegister") :- P = (nest; legacy).
field((P, risks), "base/fieldTypes/identifier", "secdeva_register_risks") :- P = (nest; legacy).
field((P, registers), "rank", "a") :- P = (nest; legacy).
field((nest, risks), "rank", "b").
field((legacy, risks), "rank", "a").
field(nest, "title", "Nest test").
field(legacy, "title", "Legacy test").
field((P, design), "title", "Design") :- P = (nest; legacy).
field((P, registers), "title", "Registers") :- P = (nest; legacy).
field((P, risks), "title", "Risks") :- P = (nest; legacy).

secdeva_test_failure(nest, "the fixture does not have a legacy project inside a project2") :-
    not secdeva_outerProject((legacy, risks), nest).

secdeva_test_failure(nest, "the phase page of nest does not show its own risk register") :-
    not secdeva_phasePageRegister((nest, design), (nest, risks), _).

secdeva_test_failure(Register, "the phase page of nest shows a register of a legacy project inside it") :-
    secdeva_phasePageRegister((nest, design), Register, _),
    Register != (nest, risks).

secdeva_test_failure(Card, "the order of the registers of nest uses a card of a legacy project inside it") :-
    secdeva_registerPlace(nest, Card, _, _),
    Card != (nest, risks).

secdeva_test_failure(Register, "the phase page of a legacy project inside a project2 shows a register of the project2") :-
    secdeva_phasePageRegister((legacy, design), Register, _).
