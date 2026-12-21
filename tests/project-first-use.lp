%* Assertion tests for the first use of a security project
(secdeva/calculations/projectSteps)

Run from the project root:

    cyberismo calc run tests/project-first-use.lp

The tests pass when "results" is empty. Each result is one failed assertion.

The fixtures are facts in this file: ten security projects, each with
two phases, the phase registers, and a few activities with a given
assessment.

* secdeva_test_new: a new project with the field "Guided set-up", in the
  state Draft. It is not set up and has no answer, so it shows the set-up,
  and its children are hidden in the tree.
* secdeva_test_old: an older project without the field. It is not set up
  either, but its tree does not change.
* secdeva_test_ready: a guided project that is set up. It has the controls
  for the next steps, and the phase progress.
* secdeva_test_noLevel: an active guided project with every field except
  the adoption step, as when someone clears the adoption step after the
  set-up. It is not set up, but it is active, so it keeps the dashboard and
  shows the notice.
* secdeva_test_yes: a guided project in the state Draft with every field and
  the answer "yes" to the software question, but without the secure
  development library. Steps 1 to 5 are done. The last step is open, so the
  project shows the set-up with the button. The design part and the tools
  part are the only parts that the button can add, because the project has
  no other library register.
* secdeva_test_lib: like secdeva_test_yes, with all library registers and
  one control from each part of the library (the template card keys of
  secdeva/templates/secureDevelopment*). The library is complete, so the
  project is set up, and a button adds nothing.
* secdeva_test_part: a guided project with every field, no answer, all
  library registers, and only the implementation part of the library. The
  part counts as the answer, but the library is missing, so step 6 is open.
  The project is active, so it shows the dashboard with the notice, and a
  button adds the four other parts.
* secdeva_test_noPart: like secdeva_test_part, with the answer "no". The
  answer decides, so the library is not required, and the project is set
  up without the other parts.
* secdeva_test_reopened: like secdeva_test_ready, after its set-up was
  finished ("Guided set-up" is false) and someone reopened it (Draft). It
  keeps the dashboard without the notice, and its tree does not change.
* secdeva_test_blocked: an active project with the answer "yes", the design
  part and the tools part, but without the other library registers. No
  button can add the other parts, so the library is missing, step 6 is open,
  and the notice shows no button.
* secdeva_test_ready, secdeva_test_noLevel, and secdeva_test_reopened answer
  "no". The library is not missing in them, because they do not want it.
* secdeva_test_ready has a subproject in its design register. The subproject
  has its own design phase and its own foundation register, with a control
  of the design part. The control belongs to the subproject, so the library
  part is not added to secdeva_test_ready. The control is only in the
  foundation phase of the subproject, also though the design register of
  secdeva_test_ready is above it.
* secdeva_test_ready has a group in its design register, with an open
  control. The group comes after the other controls of the register, so the
  control is the last step, also though its own rank is the same as the rank
  of ready_design.
* secdeva_test_lib has a control in a group below its foundation register.
  The control still belongs to the foundation phase.
* All projects except secdeva_test_new, secdeva_test_old, secdeva_test_yes,
  and secdeva_test_reopened are active: the button of the last step
  activates a project.
*%

% The projects

secdeva_test_project(secdeva_test_new, "Untitled security project").
secdeva_test_project(secdeva_test_old, "Untitled development project").
secdeva_test_project(secdeva_test_ready, "Acme gateway").
secdeva_test_project(secdeva_test_noLevel, "Acme sensor").
secdeva_test_project(secdeva_test_yes, "Acme controller").
secdeva_test_project(secdeva_test_lib, "Acme hub").
secdeva_test_project(secdeva_test_part, "Acme relay").
secdeva_test_project(secdeva_test_noPart, "Acme bridge").
secdeva_test_project(secdeva_test_reopened, "Acme router").
secdeva_test_project(secdeva_test_blocked, "Acme switch").

secdeva_test_card(P, "secdeva/cardTypes/project2") :- secdeva_test_project(P, _).
field(P, "title", T) :- secdeva_test_project(P, T).
field(P, "base/fieldTypes/adoptionStep", "step1") :-
  secdeva_test_project(P, _), P != secdeva_test_noLevel.
field(P, "secdeva/fieldTypes/guidedSetUp", "true") :-
  secdeva_test_project(P, _), P != secdeva_test_old, P != secdeva_test_reopened.
field(secdeva_test_reopened, "secdeva/fieldTypes/guidedSetUp", "false").

secdeva_test_draft(secdeva_test_new).
secdeva_test_draft(secdeva_test_old).
secdeva_test_draft(secdeva_test_yes).
secdeva_test_draft(secdeva_test_reopened).
field(P, "workflowState", "Draft") :- secdeva_test_draft(P).
field(P, "workflowState", "Active") :- secdeva_test_project(P, _), not secdeva_test_draft(P).

field(secdeva_test_ready, "secdeva/fieldTypes/description", "A gateway for building automation devices.").
field(secdeva_test_ready, "base/fieldTypes/owner", "owner@example.com").
field(secdeva_test_noLevel, "secdeva/fieldTypes/description", "A sensor.").
field(secdeva_test_noLevel, "base/fieldTypes/owner", "owner@example.com").
field(secdeva_test_reopened, "secdeva/fieldTypes/description", "A router.").
field(secdeva_test_reopened, "base/fieldTypes/owner", "owner@example.com").

secdeva_test_complete(secdeva_test_yes).
secdeva_test_complete(secdeva_test_lib).
secdeva_test_complete(secdeva_test_part).
secdeva_test_complete(secdeva_test_noPart).
secdeva_test_complete(secdeva_test_blocked).
field(P, "secdeva/fieldTypes/description", "A device.") :- secdeva_test_complete(P).
field(P, "base/fieldTypes/owner", "owner@example.com") :- secdeva_test_complete(P).

field(secdeva_test_ready, "secdeva/fieldTypes/projectWritesSoftware", "no").
field(secdeva_test_noLevel, "secdeva/fieldTypes/projectWritesSoftware", "no").
field(secdeva_test_noPart, "secdeva/fieldTypes/projectWritesSoftware", "no").
field(secdeva_test_reopened, "secdeva/fieldTypes/projectWritesSoftware", "no").
field(P, "secdeva/fieldTypes/projectWritesSoftware", "yes") :-
  secdeva_test_complete(P), P != secdeva_test_part, P != secdeva_test_noPart.

% The library registers of secdeva_test_lib and secdeva_test_part. The design
% register is in the fixtures of every project.

secdeva_test_libraryProject(secdeva_test_lib).
secdeva_test_libraryProject(secdeva_test_part).
secdeva_test_libraryProject(secdeva_test_noPart).

secdeva_test_libraryRegister("secdeva_register_implementation-controls").
secdeva_test_libraryRegister("secdeva_register_releases-controls").
secdeva_test_libraryRegister("secdeva_register_verification-controls").

secdeva_test_card((P, register, I), "ismsa/cardTypes/register") :-
  secdeva_test_libraryProject(P), secdeva_test_libraryRegister(I).
parent((P, register, I), P) :-
  secdeva_test_libraryProject(P), secdeva_test_libraryRegister(I).
field((P, register, I), "base/fieldTypes/identifier", I) :-
  secdeva_test_libraryProject(P), secdeva_test_libraryRegister(I).

% Controls created from a template card of the library. The template card
% key is a constant, as in the facts of a real card.
% secdeva_test_libraryControl(Project, Register, TemplateCardKey)

secdeva_test_libraryControl(secdeva_test_lib, "secdeva_register_implementation-controls", secdeva_c0wtj0ci).
secdeva_test_libraryControl(secdeva_test_lib, "secdeva_register_releases-controls", secdeva_8nil3vzn).
secdeva_test_libraryControl(secdeva_test_lib, "secdeva_register_verification-controls", secdeva_hm5obl63).
secdeva_test_libraryControl(secdeva_test_lib, design, secdeva_2b7juhs8).
secdeva_test_libraryControl(secdeva_test_lib, design, secdeva_6hi0ey5v).
secdeva_test_libraryControl(secdeva_test_part, "secdeva_register_implementation-controls", secdeva_c0wtj0ci).
secdeva_test_libraryControl(secdeva_test_noPart, "secdeva_register_implementation-controls", secdeva_c0wtj0ci).
secdeva_test_libraryControl(secdeva_test_blocked, design, secdeva_2b7juhs8).
secdeva_test_libraryControl(secdeva_test_blocked, design, secdeva_6hi0ey5v).

% A subproject in the design register of secdeva_test_ready, with a control
% of the design part of the library

secdeva_test_card(ready_sub, "secdeva/cardTypes/project2").
parent(ready_sub, (secdeva_test_ready, register, design)).
secdeva_test_card((ready_sub, phase, P), "secdeva/cardTypes/phase") :- secdeva_test_phase(P, _, _, _).
parent((ready_sub, phase, P), ready_sub) :- secdeva_test_phase(P, _, _, _).
field((ready_sub, phase, P), "base/fieldTypes/identifier", I) :- secdeva_test_phase(P, _, I, _).
secdeva_test_card((ready_sub, register, foundation), "ismsa/cardTypes/register").
parent((ready_sub, register, foundation), ready_sub).
field((ready_sub, register, foundation), "rank", "0|b").
field((ready_sub, register, foundation), "base/fieldTypes/identifier", "secdeva_register_foundation-controls").
secdeva_test_card(ready_subControl, "ismsa/cardTypes/internalControl").
parent(ready_subControl, (ready_sub, register, foundation)).
field(ready_subControl, "rank", "0|a").
field(ready_subControl, "base/fieldTypes/assessment", "notStarted").

% A group after the other controls of the design register of
% secdeva_test_ready, with an open control. The rank of the control is the
% same as the rank of ready_design.

secdeva_test_card(ready_group, "base/cardTypes/page").
parent(ready_group, (secdeva_test_ready, register, design)).
field(ready_group, "rank", "0|d").
secdeva_test_card(ready_grouped, "ismsa/cardTypes/internalControl").
parent(ready_grouped, ready_group).
field(ready_grouped, "rank", "0|b").
field(ready_grouped, "base/fieldTypes/assessment", "notStarted").
field(ready_subControl, "templateCardKey", secdeva_2b7juhs8).

% A group below the foundation register of secdeva_test_lib, with a control

secdeva_test_card(lib_group, "base/cardTypes/page").
parent(lib_group, (secdeva_test_lib, register, foundation)).
secdeva_test_card(lib_grouped, "ismsa/cardTypes/internalControl").
parent(lib_grouped, lib_group).
field(lib_grouped, "rank", "0|a").
field(lib_grouped, "base/fieldTypes/assessment", "notStarted").

secdeva_test_card((P, control, K), "ismsa/cardTypes/internalControl") :- secdeva_test_libraryControl(P, _, K).
parent((P, control, K), (P, register, I)) :- secdeva_test_libraryControl(P, I, K).
field((P, control, K), "templateCardKey", K) :- secdeva_test_libraryControl(P, _, K).

% Two phases and their registers in each project

secdeva_test_phase(foundation, "0|b", "secdeva_phase_foundation", "secdeva_register_foundation-controls").
secdeva_test_phase(design, "0|c", "secdeva_phase_design", "secdeva_register_design-controls").

secdeva_test_phaseCard(P, Name, (P, phase, Name)) :- secdeva_test_project(P, _), secdeva_test_phase(Name, _, _, _).
secdeva_test_registerCard(P, Name, (P, register, Name)) :- secdeva_test_project(P, _), secdeva_test_phase(Name, _, _, _).

secdeva_test_card(Phase, "secdeva/cardTypes/phase") :- secdeva_test_phaseCard(_, _, Phase).
parent(Phase, P) :- secdeva_test_phaseCard(P, _, Phase).
field(Phase, "rank", R) :- secdeva_test_phaseCard(_, N, Phase), secdeva_test_phase(N, R, _, _).
field(Phase, "base/fieldTypes/identifier", I) :- secdeva_test_phaseCard(_, N, Phase), secdeva_test_phase(N, _, I, _).

secdeva_test_card(Register, "ismsa/cardTypes/register") :- secdeva_test_registerCard(_, _, Register).
parent(Register, P) :- secdeva_test_registerCard(P, _, Register).
field(Register, "rank", R) :- secdeva_test_registerCard(_, N, Register), secdeva_test_phase(N, R, _, _).
field(Register, "base/fieldTypes/identifier", I) :- secdeva_test_registerCard(_, N, Register), secdeva_test_phase(N, _, _, I).

% The controls: secdeva_test_control(Project, Control, Phase, Rank, Identifier, Assessment)

secdeva_test_control(secdeva_test_ready, ready_roles, foundation, "0|a", "secdeva_control_assign-people-to-project-roles", "ok").
secdeva_test_control(secdeva_test_ready, ready_other, foundation, "0|b", "secdeva_test_control_other", "notStarted").
secdeva_test_control(secdeva_test_ready, ready_threats, design, "0|a", "secdeva_control_threat-models", "notStarted").
secdeva_test_control(secdeva_test_ready, ready_design, design, "0|b", "secdeva_test_control_design", "inProgress").
secdeva_test_control(secdeva_test_ready, ready_notNeeded, design, "0|c", "secdeva_test_control_not-needed", "notApplicable").
secdeva_test_control(secdeva_test_ready, ready_later, design, "0|0", "secdeva_test_control_later", "notStarted").
secdeva_test_control(secdeva_test_new, new_roles, foundation, "0|a", "secdeva_control_assign-people-to-project-roles", "notStarted").
secdeva_test_control(secdeva_test_new, new_risks, design, "0|a", "secdeva_control_high-level-risks", "notStarted").
secdeva_test_control(secdeva_test_old, old_roles, foundation, "0|a", "secdeva_control_assign-people-to-project-roles", "inProgress").

secdeva_test_card(C, "ismsa/cardTypes/internalControl") :- secdeva_test_control(_, C, _, _, _, _).
parent(C, Register) :- secdeva_test_control(P, C, Phase, _, _, _), secdeva_test_registerCard(P, Phase, Register).
field(C, "rank", R) :- secdeva_test_control(_, C, _, R, _, _).
field(C, "title", I) :- secdeva_test_control(_, C, _, _, I, _).
field(C, "base/fieldTypes/identifier", I) :- secdeva_test_control(_, C, _, _, I, _).
field(C, "base/fieldTypes/assessment", A) :- secdeva_test_control(_, C, _, _, _, A).

% ready_later is on adoption step 2, and the project is on step 1. It is first
% in the tree of its register.

field(ready_later, "base/fieldTypes/adoptionStep", "step2").

projectCard(Card) :- secdeva_test_card(Card, _).
field(Card, "cardType", Type) :- secdeva_test_card(Card, Type).

%
% Assertions
%

secdeva_test_failure(Subject, Reason) :- secdeva_test_failure_(Subject, Reason).

% Set-up

secdeva_test_expectSetUp(secdeva_test_ready).
secdeva_test_expectSetUp(secdeva_test_lib).
secdeva_test_expectSetUp(secdeva_test_noPart).
secdeva_test_expectSetUp(secdeva_test_reopened).

secdeva_test_failure_(P, "is set up, but should not be") :-
  secdeva_test_project(P, _), secdeva_projectSetUp(P), not secdeva_test_expectSetUp(P).
secdeva_test_failure_(P, "is not set up, but should be") :-
  secdeva_test_expectSetUp(P), not secdeva_projectSetUp(P).

secdeva_test_expectSetUpStepDone(secdeva_test_new, 4).
secdeva_test_expectSetUpStepDone(secdeva_test_noLevel, 1).
secdeva_test_expectSetUpStepDone(secdeva_test_noLevel, 2).
secdeva_test_expectSetUpStepDone(secdeva_test_noLevel, 3).
secdeva_test_expectSetUpStepDone(secdeva_test_noLevel, 5..6).
secdeva_test_expectSetUpStepDone(secdeva_test_yes, 1..5).
secdeva_test_expectSetUpStepDone(secdeva_test_part, 1..5).
secdeva_test_expectSetUpStepDone(secdeva_test_blocked, 1..5).

secdeva_test_failure_((P, N), "set-up step should be done") :-
  secdeva_test_expectSetUpStepDone(P, N), not secdeva_projectSetUpStepDone(P, N).
secdeva_test_failure_((P, N), "set-up step should not be done") :-
  secdeva_projectSetUpStepDone(P, N),
  P != secdeva_test_ready, P != secdeva_test_old, P != secdeva_test_lib, P != secdeva_test_noPart,
  P != secdeva_test_reopened,
  secdeva_test_project(P, _),
  not secdeva_test_expectSetUpStepDone(P, N).

% The view: the dashboard when the project is active, and the notice when a
% set-up step is open in the dashboard view

secdeva_test_expectDashboard(secdeva_test_ready).
secdeva_test_expectDashboard(secdeva_test_lib).
secdeva_test_expectDashboard(secdeva_test_noLevel).
secdeva_test_expectDashboard(secdeva_test_part).
secdeva_test_expectDashboard(secdeva_test_noPart).
secdeva_test_expectDashboard(secdeva_test_reopened).
secdeva_test_expectDashboard(secdeva_test_blocked).

secdeva_test_expectNotice(secdeva_test_noLevel).
secdeva_test_expectNotice(secdeva_test_part).
secdeva_test_expectNotice(secdeva_test_blocked).

secdeva_test_failure_(P, "should show the dashboard") :-
  secdeva_test_expectDashboard(P), not secdeva_projectDashboardView(P).
secdeva_test_failure_(P, "should show the set-up") :-
  secdeva_test_project(P, _), secdeva_projectDashboardView(P), not secdeva_test_expectDashboard(P).
secdeva_test_failure_(P, "should show the notice") :-
  secdeva_test_expectNotice(P), not secdeva_projectSetUpNotice(P).
secdeva_test_failure_(P, "should not show the notice") :-
  secdeva_test_project(P, _), secdeva_projectSetUpNotice(P), not secdeva_test_expectNotice(P).

% The tree

secdeva_test_expectHidden(secdeva_test_new).
secdeva_test_expectHidden(secdeva_test_yes).

% The library

secdeva_test_failure_(P, "should not have the library") :-
  secdeva_test_project(P, _), secdeva_projectHasLibraryPart(P, _),
  P != secdeva_test_lib, P != secdeva_test_part, P != secdeva_test_noPart,
  P != secdeva_test_blocked.
secdeva_test_failure_(secdeva_test_lib, "the library should have five parts") :-
  not 5 #count { T : secdeva_installableExtension(_, "the secure development library", T, _), secdeva_extensionAdded(secdeva_test_lib, T) } 5.
secdeva_test_failure_(secdeva_test_part, "the library should have one part") :-
  not 1 #count { T : secdeva_installableExtension(_, "the secure development library", T, _), secdeva_extensionAdded(secdeva_test_part, T) } 1.

% The library is missing after a "yes", and when a project without an answer
% has only a part of it. It is not missing after a "no", also when the project
% has a part of it.

secdeva_test_expectMissing(secdeva_test_yes).
secdeva_test_expectMissing(secdeva_test_part).
secdeva_test_expectMissing(secdeva_test_blocked).

secdeva_test_failure_(P, "the library should be missing") :-
  secdeva_test_expectMissing(P), not secdeva_projectLibraryMissing(P).
secdeva_test_failure_(P, "the library should not be missing") :-
  secdeva_test_project(P, _), secdeva_projectLibraryMissing(P),
  not secdeva_test_expectMissing(P).

% The parts that the action buttons add: one create effect for each missing
% part, under the register of the part. A complete library gives no effect,
% so a second click makes no copies.
% secdeva_test_expectAdd(Project, Template, RegisterIdentifier)

secdeva_test_expectAdd(secdeva_test_yes, "secdeva/templates/secureDevelopmentDesign", "secdeva_register_design-controls").
secdeva_test_expectAdd(secdeva_test_yes, "secdeva/templates/secureDevelopmentTools", "secdeva_register_design-controls").
secdeva_test_expectAdd(secdeva_test_part, "secdeva/templates/secureDevelopmentDesign", "secdeva_register_design-controls").
secdeva_test_expectAdd(secdeva_test_part, "secdeva/templates/secureDevelopmentTools", "secdeva_register_design-controls").
secdeva_test_expectAdd(secdeva_test_part, "secdeva/templates/secureDevelopmentReleases", "secdeva_register_releases-controls").
secdeva_test_expectAdd(secdeva_test_part, "secdeva/templates/secureDevelopmentVerification", "secdeva_register_verification-controls").

secdeva_test_add(P, Template, RegisterIdentifier) :-
  secdeva_projectLibraryPartToAdd(P, Template, Register),
  field(Register, "base/fieldTypes/identifier", RegisterIdentifier),
  parent(Register, P).

secdeva_test_failure_((P, Template), "the part should be added by the action") :-
  secdeva_test_expectAdd(P, Template, I), not secdeva_test_add(P, Template, I).
secdeva_test_failure_((P, Template, I), "the part should not be added by the action") :-
  secdeva_test_add(P, Template, I),
  secdeva_test_expectMissing(P),
  not secdeva_test_expectAdd(P, Template, I).
secdeva_test_failure_((P, Template), "a complete library should add nothing") :-
  secdeva_projectLibraryPartToAdd(secdeva_test_lib, Template, _), P = secdeva_test_lib.

secdeva_test_failure_(P, "the children should be hidden") :-
  secdeva_test_expectHidden(P),
  parent(C, P), not hiddenInTreeView(C).
secdeva_test_failure_(P, "the children should not be hidden") :-
  secdeva_test_project(P, _), not secdeva_test_expectHidden(P),
  parent(C, P), hiddenInTreeView(C).

% Next steps of the ready project: the open first step first, then the other
% open controls in the order of the navigation tree. Done and not needed
% controls are not steps.

secdeva_test_expectNext(1, ready_threats).
secdeva_test_expectNext(2, ready_other).
secdeva_test_expectNext(3, ready_design).
secdeva_test_expectNext(4, ready_grouped).

secdeva_test_failure_((I, C), "should be next step number I") :-
  secdeva_test_expectNext(I, C), not secdeva_projectNextStep(secdeva_test_ready, I, C).
secdeva_test_failure_((I, C), "is a next step, but should not be") :-
  secdeva_projectNextStep(secdeva_test_ready, I, C), not secdeva_test_expectNext(I, C).

secdeva_test_failure_(secdeva_test_ready, "open step count should be 4") :-
  not secdeva_projectOpenStepCount(secdeva_test_ready, 4).

secdeva_test_failure_(secdeva_test_ready, "the step indexes should be unique") :-
  secdeva_projectStepIndex(secdeva_test_ready, I, C1),
  secdeva_projectStepIndex(secdeva_test_ready, I, C2),
  C1 != C2.

secdeva_test_failure_(ready_threats, "the label of a first step should be its short label") :-
  not secdeva_projectStepLabel(secdeva_test_ready, ready_threats, "Model the threats").

% The steps of a phase, which the phase page lists: the controls of the phase
% at the adoption step of the project, in the order of the navigation tree.

secdeva_test_expectPhaseStep(design, 1, ready_threats).
secdeva_test_expectPhaseStep(design, 2, ready_design).
secdeva_test_expectPhaseStep(design, 3, ready_notNeeded).
secdeva_test_expectPhaseStep(design, 4, ready_grouped).

secdeva_test_failure_(C, "should be a step of its phase") :-
  secdeva_test_expectPhaseStep(Name, _, C),
  secdeva_test_phaseCard(secdeva_test_ready, Name, Phase),
  not secdeva_projectPhaseStep(secdeva_test_ready, Phase, C).
secdeva_test_failure_(C, "is a step of the design phase, but should not be") :-
  secdeva_test_phaseCard(secdeva_test_ready, design, Phase),
  secdeva_projectPhaseStep(secdeva_test_ready, Phase, C),
  not secdeva_test_expectPhaseStep(design, _, C).
secdeva_test_failure_((C1, C2), "the tree rank should put the first card before the second") :-
  secdeva_test_expectPhaseStep(Name, I1, C1), secdeva_test_expectPhaseStep(Name, I2, C2), I1 < I2,
  secdeva_projectTreeRank(secdeva_test_ready, C1, R1),
  secdeva_projectTreeRank(secdeva_test_ready, C2, R2),
  R1 >= R2.

% Phase progress

secdeva_test_expectPhase(foundation, 50).
secdeva_test_expectPhase(design, 25).

secdeva_test_failure_(Name, "phase progress") :-
  secdeva_test_expectPhase(Name, V),
  secdeva_test_phaseCard(secdeva_test_ready, Name, Phase),
  not secdeva_projectPhaseProgress(secdeva_test_ready, Phase, V).

result((Subject, Reason)) :- secdeva_test_failure(Subject, Reason).

% Parts that no button can add, because their register is missing. The
% fixtures have the design register only, except in the library projects.

secdeva_test_failure_(P, "should have three blocked parts") :-
  secdeva_test_blocked_(P),
  not 3 #count { T : secdeva_projectLibraryPartBlocked(P, _, T) } 3.
secdeva_test_blocked_(secdeva_test_yes).
secdeva_test_blocked_(secdeva_test_blocked).
secdeva_test_failure_(P, "should have no blocked part") :-
  secdeva_test_libraryProject(P), secdeva_projectLibraryPartBlocked(P, _, _).
secdeva_test_failure_(secdeva_test_blocked, "should have nothing to add") :-
  secdeva_projectLibraryPartToAdd(secdeva_test_blocked, _, _).

% A grouped control belongs to the phase of its register.

secdeva_test_failure_(lib_grouped, "should be in the foundation phase") :-
  not secdeva_projectControlPhase(secdeva_test_lib, lib_grouped, (secdeva_test_lib, phase, foundation), _).

% A control of a subproject is only in the phase of its own register, also
% when a register of the outer project is above it.

secdeva_test_failure_(ready_subControl, "should be in the foundation phase of the subproject only") :-
  not 1 #count { Phase : secdeva_projectControlPhase(_, ready_subControl, Phase, _) } 1.
secdeva_test_failure_(ready_subControl, "should be in the foundation phase of the subproject") :-
  not secdeva_projectControlPhase(ready_sub, ready_subControl, (ready_sub, phase, foundation), _).

% A project without an adoption step fails a policy check. The projects in
% Draft and the projects with a step do not.

secdeva_test_failure_(secdeva_test_noLevel, "should fail the adoption step check") :-
  not policyCheckFailure(secdeva_test_noLevel, "Secure development", "Target adoption step is a required field", _, "base/fieldTypes/adoptionStep").
secdeva_test_failure_(P, "should not fail the adoption step check") :-
  secdeva_test_project(P, _), P != secdeva_test_noLevel,
  policyCheckFailure(P, "Secure development", "Target adoption step is a required field", _, _).

% secdeva asks no question about the field "Must meet the EU CRA"
% (secdeva/fieldTypes/projectCra). The eu-cra module adds the question. The
% projects that are set up have no answer to it.

secdeva_test_failure_(secdeva_test_ready, "should not ask about the EU CRA in secdeva") :-
  secdeva_projectQuestion(_, "secdeva/fieldTypes/projectCra", _).
secdeva_test_failure_(secdeva_test_ready, "should not require a library for the EU CRA field in secdeva") :-
  secdeva_projectQuestionAdds("secdeva/fieldTypes/projectCra", _).

% secdeva asks no question about the field "Evaluated under Common Criteria"
% (secdeva/fieldTypes/projectCommonCriteria). The common-criteria module adds
% the question.

secdeva_test_failure_(secdeva_test_ready, "should not ask about Common Criteria in secdeva") :-
  secdeva_projectQuestion(_, "secdeva/fieldTypes/projectCommonCriteria", _).
secdeva_test_failure_(secdeva_test_ready, "should not require a library for the Common Criteria field in secdeva") :-
  secdeva_projectQuestionAdds("secdeva/fieldTypes/projectCommonCriteria", _).
